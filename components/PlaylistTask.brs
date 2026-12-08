sub init()
    m.top.functionName = "loadPlaylist"
end sub

' Filmes + episódios guardados no máximo. Listas Xtream completas têm centenas
' de milhares; acima disso o Roku fica sem memória.
function maxVod() as Integer
    return 20000
end function

sub loadPlaylist()
    m.downloadError = "Não foi possível baixar a lista. Verifique o endereço e a sua conexão."
    url = m.top.url
    if LCase(Left(url, 4)) = "http"
        path = download(url)
    else
        ' Arquivo enviado pelo celular
        path = url
        if not CreateObject("roFileSystem").Exists(path)
            path = invalid
            m.downloadError = "O arquivo enviado pelo celular não está mais na TV. Envie de novo pela página do QR Code."
        end if
    end if
    if path = invalid
        m.top.error = m.downloadError
        m.top.done = true
        return
    end if

    favSet = {}
    for each f in m.top.favorites
        if f.u <> invalid then favSet[f.u] = true
    end for

    m.top.stage = "Organizando canais, filmes e séries..."
    m.top.progress = 0
    try
        result = parseFile(path, favSet)
    catch e
        if path <> url then DeleteFile(path)
        m.top.error = "A TV teve um erro ao ler a lista: " + e.message
        m.top.done = true
        return
    end try
    if path <> url then DeleteFile(path)
    c = result.counts
    if c.live + c.movies + c.series = 0
        m.top.error = emptyListError(result.sample)
    else
        m.top.error = ""
        m.top.favLoc = result.favLoc
        m.top.counts = c
        m.top.movies = result.movies.root
        m.top.series = result.series.root
        m.top.content = result.live.root
    end if
    m.top.done = true
end sub

' Baixa a lista para um arquivo temporário e devolve o caminho
function download(url as String) as Dynamic
    path = "tmp:/playlist.m3u"
    port = CreateObject("roMessagePort")
    xfer = CreateObject("roUrlTransfer")
    xfer.SetMessagePort(port)
    xfer.SetUrl(url)
    xfer.SetCertificatesFile("common:/certs/ca-bundle.crt")
    xfer.InitClientCertificates()
    xfer.EnableEncodings(true)
    if not xfer.AsyncGetToFile(path) then return invalid

    ' Sem tempo limite fixo: listas grandes em internet lenta demoram.
    ' Só desiste se o servidor ficar 60 s sem mandar nada.
    fs = CreateObject("roFileSystem")
    m.top.stage = "Conectando ao servidor da lista..."
    lastSize = -1
    idle = 0
    msg = invalid
    while true
        msg = wait(500, port)
        if type(msg) = "roUrlEvent" then exit while
        size = 0
        st = fs.Stat(path)
        if st <> invalid and st.size <> invalid then size = st.size
        if size <> lastSize
            lastSize = size
            idle = 0
            if size > 0 then m.top.stage = "Baixando a lista... " + formatMb(size)
        else
            idle = idle + 500
            if idle >= 60000
                xfer.AsyncCancel()
                DeleteFile(path)
                m.downloadError = "O servidor da lista parou de responder. Tente de novo em instantes."
                return invalid
            end if
        end if
    end while
    code = msg.GetResponseCode()
    if code <> 200
        if code > 0
            m.downloadError = "O servidor da lista recusou o pedido (erro HTTP " + code.ToStr() + "). Confira o endereço, o usuário e a senha."
        else
            m.downloadError = "Não foi possível conectar ao servidor da lista (" + msg.GetFailureReason() + ")."
        end if
        DeleteFile(path)
        return invalid
    end if
    return path
end function

' Explica o que veio no lugar de uma lista M3U
function emptyListError(text as String) as String
    t = LCase(Left(text.Trim(), 2000))
    if t = ""
        return "O servidor respondeu, mas a lista veio vazia. O acesso pode ter expirado, o usuário e a senha podem estar errados, ou o servidor não aceita listas pedidas pelo Roku."
    end if
    if Instr(1, t, "<html") > 0 or Instr(1, t, "<!doctype") > 0
        return "O servidor devolveu uma página da web em vez de uma lista M3U. O endereço pode estar errado ou o site pode estar bloqueado na sua internet."
    end if
    return "A lista foi baixada, mas nenhum canal foi encontrado nela. Início da resposta: " + Left(text.Trim(), 80)
end function

' Separa a lista em três árvores:
'   ao vivo: categoria > canal
'   filmes:  categoria > filme
'   séries:  categoria > série > episódio
' favLoc guarda onde cada canal favorito ficou: url -> [categoria, posição]
' O arquivo é lido em pedaços: ReadAsciiFile devolve vazio para listas grandes.
function parseFile(path as String, favSet as Object) as Object
    p = {
        live: newSection(), movies: newSection(), series: newSection(),
        shows: {}, favLoc: {}, favSet: favSet, extinf: "", extgrp: "", headers: [], sample: "",
        counts: { live: 0, movies: 0, series: 0, episodes: 0, skipped: 0 },
        catNames: categoryNames(),
        epRegex: CreateObject("roRegex", "^(.*?)[\s._|:-]*[Ss](\d{1,2})[\s._-]*[Ee](\d{1,3})(.*)$", "")
    }
    st = CreateObject("roFileSystem").Stat(path)
    size = 0
    if st <> invalid and st.size <> invalid then size = st.size
    chunkSize = 1048576
    offset = 0
    chunk = CreateObject("roByteArray")
    while offset < size
        chunk.ReadFile(path, offset, chunkSize)
        if chunk.Count() = 0 then exit while
        ' Termina o pedaço no último fim de linha, para não partir linhas nem acentos
        if offset + chunk.Count() < size
            while chunk.Count() > 0 and chunk[chunk.Count() - 1] <> 10
                chunk.Pop()
            end while
            if chunk.Count() = 0 then chunk.ReadFile(path, offset, chunkSize)
        end if
        text = chunk.ToAsciiString()
        if p.sample = "" then p.sample = Left(text, 2000)
        for each raw in text.Split(Chr(10))
            parseLine(p, raw)
        end for
        offset = offset + chunk.Count()
        m.top.progress = Int(offset * 100.0 / size)
    end while
    return p
end function

sub parseLine(p as Object, raw as String)
    line = raw.Trim()
    if line = ""
        ' linha vazia
    else if Left(line, 8) = "#EXTINF:"
        ' Só é interpretada se o item entrar na lista
        p.extinf = line
        p.extgrp = ""
        p.headers = []
    else if Left(line, 8) = "#EXTGRP:"
        p.extgrp = Mid(line, 9).Trim()
    else if Left(line, 11) = "#EXTVLCOPT:"
        opt = Mid(line, 12)
        lo = LCase(opt)
        if Left(lo, 16) = "http-user-agent=" then p.headers.Push("User-Agent:" + Mid(opt, 17))
        if Left(lo, 14) = "http-referrer=" then p.headers.Push("Referer:" + Mid(opt, 15))
    else if Left(line, 1) <> "#" and Instr(1, line, "://") > 0
        kind = urlKind(line)
        if kind <> "live" and p.counts.movies + p.counts.episodes >= maxVod()
            p.counts.skipped = p.counts.skipped + 1
            p.extinf = ""
            p.headers = []
            return
        end if
        if p.extinf <> ""
            info = parseExtInf(p.extinf)
        else
            info = { name: line, logo: "", group: "" }
        end if
        if info.group = "" then info.group = p.extgrp
        ' O nome só é analisado (S01E02) quando o item é filme ou série
        ep = []
        if kind <> "live" then ep = p.epRegex.Match(info.name)
        if kind = "file"
            if ep.Count() > 0 or looksLikeSeries(info.group)
                kind = "series"
            else
                kind = "movie"
            end if
        end if
        groupName = cleanGroup(info.group, p.catNames)

        if kind = "live"
            g = sectionGroup(p.live, groupName)
            ch = g.node.createChild("ContentNode")
            fillItem(ch, info.name, line, info.logo, p.headers)
            p.counts.live = p.counts.live + 1
            if p.favSet.DoesExist(line)
                ch.addFields({ isFav: true })
                p.favLoc[line] = [g.idx, g.node.getChildCount() - 1]
            end if
        else if kind = "movie"
            g = sectionGroup(p.movies, groupName)
            fillItem(g.node.createChild("ContentNode"), info.name, line, info.logo, p.headers)
            p.counts.movies = p.counts.movies + 1
        else
            g = sectionGroup(p.series, groupName)
            showName = info.name
            season = 1
            epNum = 0
            rest = ""
            if ep.Count() > 0
                if ep[1].Trim() <> "" then showName = ep[1].Trim()
                season = ep[2].ToInt()
                epNum = ep[3].ToInt()
                rest = cleanTitle(ep[4])
            end if

            key = groupName + "|" + LCase(showName)
            show = p.shows[key]
            if show = invalid
                show = g.node.createChild("ContentNode")
                show.title = showName
                show.hdPosterUrl = info.logo
                p.shows[key] = show
                p.counts.series = p.counts.series + 1
            end if

            if epNum = 0 then epNum = show.getChildCount() + 1
            if rest = "" then rest = "Episódio " + epNum.ToStr()
            epNode = show.createChild("ContentNode")
            fillItem(epNode, rest, line, info.logo, p.headers)
            epNode.shortDescriptionLine1 = "T" + season.ToStr() + " · E" + pad2(epNum)
            p.counts.episodes = p.counts.episodes + 1
        end if

        p.extinf = ""
        p.headers = []
    end if
end sub

' Decide pelo endereço se a entrada é canal ao vivo, filme, série, ou um
' arquivo de vídeo que depende do nome ("file").
' Servidores Xtream usam /movie/ e /series/ na URL. Nas outras listas,
' só é filme ou série o que aponta para um arquivo de vídeo (.mp4, .mkv...):
' categorias como "Filmes e Séries" muitas vezes são canais ao vivo.
function urlKind(url as String) as String
    u = LCase(url)
    if Instr(1, u, "/movie/") > 0 then return "movie"
    if Instr(1, u, "/series/") > 0 then return "series"
    if Instr(1, u, "/live/") > 0 then return "live"
    ext = extensionOf(u)
    if ext = "mp4" or ext = "mkv" or ext = "avi" or ext = "mov" or ext = "webm" then return "file"
    return "live"
end function

function looksLikeSeries(group as String) as Boolean
    g = LCase(group)
    for each w in ["serie", "ries", "temporada", "season"]
        if Instr(1, g, w) > 0 then return true
    end for
    return false
end function

function extensionOf(lowerUrl as String) as String
    u = lowerUrl
    q = Instr(1, u, "?")
    if q > 0 then u = Left(u, q - 1)
    parts = u.Split("/")
    file = parts[parts.Count() - 1]
    dot = file.Split(".")
    if dot.Count() < 2 then return ""
    return dot[dot.Count() - 1]
end function

' "Filmes | Ação" vira "Ação"; "News" vira "Notícias"
function cleanGroup(group as String, names as Object) as String
    parts = group.Split("|")
    name = parts[parts.Count() - 1].Trim()
    if name = "" then return "Outros"
    return translateCategory(name, names)
end function

function cleanTitle(s as String) as String
    t = s.Trim()
    while Len(t) > 0 and Instr(1, "-:|._", Left(t, 1)) > 0
        t = Mid(t, 2).Trim()
    end while
    return t
end function

function newSection() as Object
    return { root: CreateObject("roSGNode", "ContentNode"), groups: {} }
end function

function sectionGroup(sec as Object, name as String) as Object
    g = sec.groups[name]
    if g = invalid
        node = sec.root.createChild("ContentNode")
        node.title = name
        g = { node: node, idx: sec.root.getChildCount() - 1 }
        sec.groups[name] = g
    end if
    return g
end function

sub fillItem(node as Object, title as String, url as String, logo as String, headers as Object)
    node.title = title
    node.url = url
    node.hdPosterUrl = logo
    if headers.Count() > 0 then node.HttpHeaders = headers
end sub

function parseExtInf(line as String) as Object
    group = attr(line, "group-title")
    ' Listas como a do iptv-org usam "Notícias;Geral" — fica a primeira
    sep = Instr(1, group, ";")
    if sep > 0 then group = Left(group, sep - 1)

    ' O nome vem depois da primeira vírgula após o último atributo entre aspas
    parts = line.Split(Chr(34))
    tail = parts[parts.Count() - 1]
    name = ""
    c = Instr(1, tail, ",")
    if c > 0 then name = Mid(tail, c + 1).Trim()
    if name = "" then name = attr(line, "tvg-name")
    if name = "" then name = "Sem nome"

    return { name: name, logo: attr(line, "tvg-logo"), group: group.Trim() }
end function

function attr(line as String, key as String) as String
    marker = key + "=" + Chr(34)
    p = Instr(1, line, marker)
    if p = 0 then return ""
    start = p + Len(marker)
    e = Instr(start, line, Chr(34))
    if e = 0 then return ""
    return Mid(line, start, e - start)
end function
