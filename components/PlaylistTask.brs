sub init()
    m.top.functionName = "loadPlaylist"
end sub

sub loadPlaylist()
    text = download(m.top.url)
    if text = invalid
        m.top.error = "Não foi possível baixar a lista. Verifique o endereço e a sua conexão."
        m.top.done = true
        return
    end if

    favSet = {}
    for each f in m.top.favorites
        if f.u <> invalid then favSet[f.u] = true
    end for

    result = parseM3U(text, favSet)
    c = result.counts
    if c.live + c.movies + c.series = 0
        m.top.error = "A lista foi baixada, mas nada foi encontrado nela."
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

function download(url as String) as Dynamic
    if LCase(Left(url, 4)) <> "http" then return invalid
    path = "tmp:/playlist.m3u"
    port = CreateObject("roMessagePort")
    xfer = CreateObject("roUrlTransfer")
    xfer.SetMessagePort(port)
    xfer.SetUrl(url)
    xfer.SetCertificatesFile("common:/certs/ca-bundle.crt")
    xfer.InitClientCertificates()
    xfer.EnableEncodings(true)
    if not xfer.AsyncGetToFile(path) then return invalid

    msg = wait(120000, port)
    if type(msg) <> "roUrlEvent"
        xfer.AsyncCancel()
        return invalid
    end if
    if msg.GetResponseCode() <> 200 then return invalid

    text = ReadAsciiFile(path)
    DeleteFile(path)
    return text
end function

' Separa a lista em três árvores:
'   ao vivo: categoria > canal
'   filmes:  categoria > filme
'   séries:  categoria > série > episódio
' favLoc guarda onde cada canal favorito ficou: url -> [categoria, posição]
function parseM3U(text as String, favSet as Object) as Object
    live = newSection()
    movies = newSection()
    series = newSection()
    shows = {}
    favLoc = {}
    counts = { live: 0, movies: 0, series: 0, episodes: 0 }
    epRegex = CreateObject("roRegex", "^(.*?)[\s._|:-]*[Ss](\d{1,2})[\s._-]*[Ee](\d{1,3})(.*)$", "")
    info = invalid
    headers = []

    for each raw in text.Split(Chr(10))
        line = raw.Trim()
        if line = ""
            ' linha vazia
        else if Left(line, 8) = "#EXTINF:"
            info = parseExtInf(line)
            headers = []
        else if Left(line, 8) = "#EXTGRP:"
            if info <> invalid and info.group = "" then info.group = Mid(line, 9).Trim()
        else if Left(line, 11) = "#EXTVLCOPT:"
            opt = Mid(line, 12)
            lo = LCase(opt)
            if Left(lo, 16) = "http-user-agent=" then headers.Push("User-Agent:" + Mid(opt, 17))
            if Left(lo, 14) = "http-referrer=" then headers.Push("Referer:" + Mid(opt, 15))
        else if Instr(1, line, "://") > 0 and Left(line, 1) <> "#"
            if info = invalid then info = { name: line, logo: "", group: "" }
            ep = epRegex.Match(info.name)
            kind = classify(line, info.group, ep.Count() > 0)
            groupName = cleanGroup(info.group)

            if kind = "live"
                g = sectionGroup(live, groupName)
                ch = g.node.createChild("ContentNode")
                fillItem(ch, info.name, line, info.logo, headers)
                counts.live = counts.live + 1
                if favSet.DoesExist(line)
                    ch.addFields({ isFav: true })
                    favLoc[line] = [g.idx, g.node.getChildCount() - 1]
                end if
            else if kind = "movie"
                g = sectionGroup(movies, groupName)
                fillItem(g.node.createChild("ContentNode"), info.name, line, info.logo, headers)
                counts.movies = counts.movies + 1
            else
                g = sectionGroup(series, groupName)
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
                show = shows[key]
                if show = invalid
                    show = g.node.createChild("ContentNode")
                    show.title = showName
                    show.hdPosterUrl = info.logo
                    shows[key] = show
                    counts.series = counts.series + 1
                end if

                if epNum = 0 then epNum = show.getChildCount() + 1
                if rest = "" then rest = "Episódio " + epNum.ToStr()
                epNode = show.createChild("ContentNode")
                fillItem(epNode, rest, line, info.logo, headers)
                epNode.shortDescriptionLine1 = "T" + season.ToStr() + " · E" + pad2(epNum)
                counts.episodes = counts.episodes + 1
            end if

            info = invalid
            headers = []
        end if
    end for

    return { live: live, movies: movies, series: series, favLoc: favLoc, counts: counts }
end function

' Decide se a entrada é canal ao vivo, filme ou episódio de série.
' Servidores Xtream usam /movie/ e /series/ na URL. Nas outras listas,
' só é filme ou série o que aponta para um arquivo de vídeo (.mp4, .mkv...):
' categorias como "Filmes e Séries" muitas vezes são canais ao vivo.
function classify(url as String, group as String, isEpisode as Boolean) as String
    u = LCase(url)
    if Instr(1, u, "/movie/") > 0 then return "movie"
    if Instr(1, u, "/series/") > 0 then return "series"
    if Instr(1, u, "/live/") > 0 then return "live"

    ext = extensionOf(u)
    isFile = (ext = "mp4" or ext = "mkv" or ext = "avi" or ext = "mov" or ext = "webm")
    if not isFile then return "live"
    if isEpisode then return "series"

    g = LCase(group)
    seriesWords = ["serie", "ries", "temporada", "season"]
    for each w in seriesWords
        if Instr(1, g, w) > 0 then return "series"
    end for
    return "movie"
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

' "Filmes | Ação" vira "Ação"
function cleanGroup(group as String) as String
    parts = group.Split("|")
    name = parts[parts.Count() - 1].Trim()
    if name = "" then name = "Outros"
    return name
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
