sub init()
    m.top.functionName = "loadPlaylist"
end sub

sub loadPlaylist()
    text = download(m.top.url)
    if text = invalid
        m.top.error = "Não foi possível baixar a lista. Verifique o endereço e a sua conexão."
    else
        favSet = {}
        for each f in m.top.favorites
            if f.u <> invalid then favSet[f.u] = true
        end for
        result = parseM3U(text, favSet)
        if result.root.getChildCount() = 0
            m.top.error = "A lista foi baixada, mas nenhum canal foi encontrado nela."
        else
            m.top.favLoc = result.favLoc
            m.top.content = result.root
        end if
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

' Monta a árvore: raiz > categorias (group-title) > canais.
' favLoc guarda onde cada favorito ficou: url -> [categoria, posição]
function parseM3U(text as String, favSet as Object) as Object
    root = CreateObject("roSGNode", "ContentNode")
    groups = {}
    groupIdx = {}
    favLoc = {}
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
            groupName = info.group
            if groupName = "" then groupName = "Outros"

            g = groups[groupName]
            if g = invalid
                g = root.createChild("ContentNode")
                g.title = groupName
                groups[groupName] = g
                groupIdx[groupName] = root.getChildCount() - 1
            end if

            ch = g.createChild("ContentNode")
            ch.title = info.name
            ch.url = line
            ch.hdPosterUrl = info.logo
            if headers.Count() > 0 then ch.HttpHeaders = headers
            if favSet.DoesExist(line)
                ch.addFields({ isFav: true })
                favLoc[line] = [groupIdx[groupName], g.getChildCount() - 1]
            end if

            info = invalid
            headers = []
        end if
    end for

    return { root: root, favLoc: favLoc }
end function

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
    if name = "" then name = "Canal sem nome"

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
