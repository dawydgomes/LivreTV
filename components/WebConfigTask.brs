' Servidor HTTP mínimo: entrega web/index.html, o estado da lista em /status,
' recebe as ações do formulário em /acao e o arquivo da lista em /arquivo.

function webPort() as Integer
    return 8888
end function

sub init()
    m.top.functionName = "serve"
    m.top.status = { state: "none", url: "", message: "" }
end sub

sub serve()
    port = CreateObject("roMessagePort")
    addr = CreateObject("roSocketAddress")
    addr.setPort(webPort())
    server = CreateObject("roStreamSocket")
    server.setMessagePort(port)
    server.setAddress(addr)
    server.notifyReadable(true)
    server.listen(4)
    if not server.eOK() then return

    ip = localIp()
    if ip = "" then return
    m.top.address = "http://" + ip + ":" + webPort().ToStr() + "/"

    m.page = CreateObject("roByteArray")
    m.page.ReadFile("pkg:/web/index.html")
    m.unescaper = CreateObject("roUrlTransfer")

    ' cachefs: costuma sobreviver ao fechar o app; tmp: é apagado
    m.fileDir = "tmp:/"
    probe = CreateObject("roByteArray")
    probe.FromAsciiString("ok")
    if probe.WriteFile("cachefs:/livretv-teste")
        DeleteFile("cachefs:/livretv-teste")
        m.fileDir = "cachefs:/"
    end if
    DeleteFile(m.fileDir + "livretv-envio.m3u")   ' sobra de versões anteriores

    clients = {}
    while true
        msg = wait(0, port)
        if type(msg) = "roSocketEvent"
            id = msg.getSocketID()
            if id = server.getID()
                if server.isReadable()
                    conn = server.accept()
                    if conn <> invalid
                        conn.setMessagePort(port)
                        conn.notifyReadable(true)
                        clients[conn.getID().ToStr()] = { sock: conn, raw: CreateObject("roByteArray"), headLen: 0, head: "", upload: invalid }
                    end if
                end if
            else
                key = id.ToStr()
                c = clients[key]
                if c <> invalid
                    done = true
                    try
                        done = readClient(c)
                    catch e
                        failUpload(c, "A TV teve um erro ao receber os dados: " + e.message)
                    end try
                    if done
                        c.sock.close()
                        clients.Delete(key)
                    end if
                end if
            end if
        end if
    end while
end sub

function localIp() as String
    for each iface in CreateObject("roDeviceInfo").GetIPAddrs().Items()
        if iface.value <> invalid and iface.value <> "" then return iface.value
    end for
    return ""
end function

' Lê o que chegou; devolve true quando a conexão deve ser fechada
function readClient(c as Object) as Boolean
    sock = c.sock
    if not sock.isReadable() then return not sock.eOK()
    avail = sock.getCountRcvBuf()
    if avail <= 0 then return true   ' o celular fechou a conexão
    chunk = CreateObject("roByteArray")
    chunk[avail - 1] = 0
    n = sock.receive(chunk, 0, avail)
    if n <= 0 then return true

    ' Arquivo da lista: grava direto no disco, sem guardar na memória
    if c.upload <> invalid then return saveUpload(c, chunk, 0, n)

    ' Copia byte a byte só até o fim do cabeçalho
    start = 0
    if c.headLen = 0
        raw = c.raw
        while start < n and c.headLen = 0
            raw.Push(chunk[start])
            start = start + 1
            k = raw.Count()
            if k >= 4
                if raw[k - 1] = 10 and raw[k - 2] = 13 and raw[k - 3] = 10 and raw[k - 4] = 13 then c.headLen = k
            end if
        end while
        if c.headLen = 0 then return raw.Count() > 16384
        c.head = bytesToString(raw, 0, c.headLen - 4)
        if Left(c.head, 14) = "POST /arquivo?" or Left(c.head, 14) = "POST /arquivo "
            if not startUpload(c) then return true
            return saveUpload(c, chunk, start, n - start)
        end if
    end if

    for i = start to n - 1
        c.raw.Push(chunk[i])
    end for
    bodyLen = c.raw.Count() - c.headLen
    if bodyLen > 16384 then return true
    if bodyLen < contentLength(c.head) then return false
    handleRequest(sock, c.head, bytesToString(c.raw, c.headLen, bodyLen))
    return true
end function

function bytesToString(raw as Object, start as Integer, count as Integer) as String
    part = CreateObject("roByteArray")
    for i = start to start + count - 1
        part.Push(raw[i])
    end for
    return part.ToAsciiString()
end function

function listPath() as String
    return m.fileDir + "livretv-lista.m3u"
end function

' Prepara o recebimento; devolve false se o arquivo foi recusado
function startUpload(c as Object) as Boolean
    size = contentLength(c.head)
    if size <= 0 or size > 100 * 1024 * 1024
        sendText(c.sock, "413 Payload Too Large", "text/plain", "")
        return false
    end if
    name = "lista.m3u"
    target = c.head.Split(" ")[1]
    q = Instr(1, target, "?")
    if q > 0
        form = parseForm(Mid(target, q + 1))
        if form.nome <> "" then name = form.nome
    end if

    ' Apaga a lista anterior antes, para as duas não disputarem o espaço do cache
    DeleteFile(listPath())
    c.upload = { size: size, left: size, name: name, ok: true, created: false }
    st = m.top.status
    st.state = "loading"
    st.message = "Recebendo o arquivo na TV..."
    m.top.status = st
    return true
end function

function saveUpload(c as Object, chunk as Object, start as Integer, count as Integer) as Boolean
    up = c.upload
    if count > 0
        if not up.ok
            ' já falhou: só descarta o resto
        else if up.created
            up.ok = chunk.AppendFile(listPath(), start, count)
        else
            up.ok = chunk.WriteFile(listPath(), start, count)
            up.created = true
        end if
        up.left = up.left - count
    end if
    if up.left > 0 then return false
    finishUpload(c)
    return true
end function

sub finishUpload(c as Object)
    up = c.upload
    path = listPath()
    saved = 0
    st = CreateObject("roFileSystem").Stat(path)
    if st <> invalid and st.size <> invalid then saved = st.size
    if not up.ok or saved <> up.size
        failUpload(c, "A TV não conseguiu guardar o arquivo inteiro (" + mb(saved) + " de " + mb(up.size) + "). Pode faltar espaço no Roku.")
        sendText(c.sock, "507 Insufficient Storage", "text/plain", "")
        return
    end if
    st = m.top.status
    st.state = "loading"
    st.message = "Arquivo recebido. Carregando na TV..."
    m.top.status = st
    m.top.request = { action: "file", url: path, name: up.name }
    sendText(c.sock, "204 No Content", "text/plain", "")
end sub

sub failUpload(c as Object, message as String)
    c.upload = invalid
    st = m.top.status
    st.state = "error"
    st.message = message
    m.top.status = st
end sub

function mb(bytes as Integer) as String
    return Str(Int(bytes / 104857.6) / 10).Trim().Replace(".", ",") + " MB"
end function

function contentLength(head as String) as Integer
    for each ln in head.Split(Chr(13) + Chr(10))
        if LCase(Left(ln, 15)) = "content-length:" then return Mid(ln, 16).Trim().ToInt()
    end for
    return 0
end function

sub handleRequest(sock as Object, head as String, body as String)
    first = head.Split(Chr(13) + Chr(10))[0].Split(" ")
    if first.Count() < 2
        sendText(sock, "400 Bad Request", "text/plain", "")
        return
    end if
    method = first[0]
    path = first[1].Split("?")[0]

    if method = "GET" and path = "/"
        sendBytes(sock, "200 OK", "text/html; charset=utf-8", m.page)
    else if method = "GET" and path = "/status"
        sendText(sock, "200 OK", "application/json; charset=utf-8", FormatJson(m.top.status))
    else if method = "POST" and path = "/acao"
        form = parseForm(body)
        action = form.acao
        if action <> "url" and action <> "sample" and action <> "reload" and action <> "xtream" and action <> "codigo"
            sendText(sock, "400 Bad Request", "text/plain", "")
            return
        end if
        url = form.url
        ' Login com código: o mesmo código vale como usuário e senha
        if action = "codigo"
            action = "xtream"
            form.usuario = form.codigo
            form.senha = form.codigo
        end if
        ' Responde "carregando" já, antes da TV processar o pedido
        st = m.top.status
        st.state = "loading"
        st.message = "Enviando para a TV..."
        m.top.status = st
        m.top.request = { action: action, url: url.Trim(), server: form.servidor.Trim(), user: form.usuario.Trim(), pass: form.senha.Trim() }
        if form.js = "1"
            sendText(sock, "204 No Content", "text/plain", "")
        else
            ' Formulário sem JavaScript: volta para a página
            sendRaw(sock, "HTTP/1.1 303 See Other" + crlf() + "Location: /" + crlf() + "Content-Length: 0" + crlf() + "Connection: close" + crlf() + crlf(), invalid)
        end if
    else
        sendText(sock, "404 Not Found", "text/plain", "")
    end if
end sub

function parseForm(body as String) as Object
    form = { acao: "", url: "", js: "", nome: "", servidor: "", usuario: "", senha: "", codigo: "" }
    for each pair in body.Split("&")
        eq = Instr(1, pair, "=")
        if eq > 0
            name = decodeForm(Left(pair, eq - 1))
            form[name] = decodeForm(Mid(pair, eq + 1))
        end if
    end for
    return form
end function

function decodeForm(s as String) as String
    return m.unescaper.Unescape(s.Replace("+", " "))
end function

function crlf() as String
    return Chr(13) + Chr(10)
end function

sub sendText(sock as Object, status as String, contentType as String, text as String)
    bytes = CreateObject("roByteArray")
    bytes.FromAsciiString(text)
    sendBytes(sock, status, contentType, bytes)
end sub

sub sendBytes(sock as Object, status as String, contentType as String, bytes as Object)
    head = "HTTP/1.1 " + status + crlf()
    head = head + "Content-Type: " + contentType + crlf()
    head = head + "Content-Length: " + bytes.Count().ToStr() + crlf()
    head = head + "Cache-Control: no-store" + crlf()
    head = head + "Connection: close" + crlf() + crlf()
    sendRaw(sock, head, bytes)
end sub

sub sendRaw(sock as Object, head as String, body as Dynamic)
    out = CreateObject("roByteArray")
    out.FromAsciiString(head)
    if body <> invalid then out.Append(body)
    total = out.Count()
    sent = 0
    tries = 0
    while sent < total and tries < 100
        n = sock.send(out, sent, total - sent)
        if n > 0
            sent = sent + n
            tries = 0
        else
            tries = tries + 1
            sleep(20)
        end if
    end while
end sub
