' Cliente da API Xtream Codes (player_api.php).
' Em vez de baixar a lista M3U inteira (que pode ter centenas de milhares de
' linhas), o login traz só as categorias; os itens de cada categoria e os
' episódios de cada série são pedidos quando o usuário abre.

sub init()
    m.top.functionName = "runRequest"
end sub

sub runRequest()
    m.acc = m.top.account
    m.esc = CreateObject("roUrlTransfer")
    m.base = m.acc.server
    m.cred = m.acc.user + "/" + m.acc.pass + "/"
    m.top.error = ""
    req = m.top.request
    try
        if req = "login"
            doLogin()
        else if req = "category"
            doCategory()
        else if req = "series"
            doSeries()
        end if
    catch e
        m.top.error = "A TV teve um erro ao ler a resposta do servidor: " + e.message
    end try
    m.top.done = true
end sub

function apiUrl(action as String, extra as String) as String
    u = m.base + "/player_api.php?username=" + m.esc.Escape(m.acc.user) + "&password=" + m.esc.Escape(m.acc.pass)
    if action <> "" then u = u + "&action=" + action
    return u + extra
end function

' GET com tempo limite. Devolve o texto, ou invalid com o motivo em m.httpError
function httpGet(url as String, timeoutMs as Integer) as Dynamic
    m.httpError = ""
    m.httpCode = 0
    port = CreateObject("roMessagePort")
    x = CreateObject("roUrlTransfer")
    x.SetMessagePort(port)
    x.SetUrl(url)
    x.SetCertificatesFile("common:/certs/ca-bundle.crt")
    x.InitClientCertificates()
    x.EnableEncodings(true)
    x.RetainBodyOnError(true)
    if not x.AsyncGetToString()
        m.httpError = "A TV não conseguiu iniciar a conexão com o servidor."
        return invalid
    end if
    msg = wait(timeoutMs, port)
    if type(msg) <> "roUrlEvent"
        x.AsyncCancel()
        m.httpError = "O servidor demorou demais para responder. Tente de novo em instantes."
        return invalid
    end if
    code = msg.GetResponseCode()
    m.httpCode = code
    if code = 200 then return msg.GetString()
    if code = 401 or code = 403
        m.httpError = "O servidor recusou o acesso (erro " + code.ToStr() + "). Confira o usuário e a senha, ou se o acesso ainda está ativo."
    else if code > 0
        m.httpError = "O servidor respondeu com erro HTTP " + code.ToStr() + ". Confira o endereço do servidor."
    else
        m.httpError = "Não foi possível conectar ao servidor (" + msg.GetFailureReason() + "). Confira o endereço e a porta."
    end if
    return invalid
end function

sub setStage(text as String, pct as Integer)
    m.top.stage = text
    m.top.progress = pct
end sub

' ---------- Login ----------

sub doLogin()
    setStage("Conectando ao servidor...", 5)
    text = httpGet(apiUrl("", ""), 30000)
    if text = invalid
        m.top.error = m.httpError
        m.top.noApi = (m.httpCode = 404)
        return
    end if
    data = ParseJson(text)
    if type(data) <> "roAssociativeArray" or type(data.user_info) <> "roAssociativeArray"
        m.top.noApi = true
        m.top.error = "O servidor respondeu, mas não é um painel Xtream. Confira o endereço do servidor (ex.: http://servidor.com:8080)."
        return
    end if

    ui = data.user_info
    if anyToStr(ui.auth) <> "1"
        m.top.error = "Usuário ou senha incorretos. Se você usa código, confira se digitou certinho."
        return
    end if
    expDate = formatExpDate(anyToStr(ui.exp_date))
    status = LCase(anyToStr(ui.status))
    if status = "expired"
        m.top.error = "Seu acesso venceu (" + expDate + "). Fale com o seu provedor para renovar."
        return
    else if status = "banned" or status = "disabled"
        m.top.error = "Seu acesso foi bloqueado pelo provedor."
        return
    end if

    m.top.info = {
        status: status,
        expDate: expDate,
        maxCons: anyToStr(ui.max_connections),
        activeCons: anyToStr(ui.active_cons),
        trial: anyToStr(ui.is_trial) = "1"
    }

    setStage("Carregando categorias de canais...", 25)
    live = categoryRoot("get_live_categories")
    setStage("Carregando categorias de filmes...", 50)
    movies = categoryRoot("get_vod_categories")
    setStage("Carregando categorias de séries...", 75)
    series = categoryRoot("get_series_categories")
    if live.getChildCount() + movies.getChildCount() + series.getChildCount() = 0
        m.top.error = "O login deu certo, mas o servidor não mandou nenhuma categoria. O acesso pode não incluir conteúdo."
        return
    end if
    setStage("Pronto!", 100)
    m.top.live = live
    m.top.movies = movies
    m.top.series = series
end sub

' "1767225600" -> "01/01/2026"
function formatExpDate(ts as String) as String
    if ts = "" or ts = "null" or ts = "0" then return "sem data de vencimento"
    d = CreateObject("roDateTime")
    d.FromSeconds(ts.ToInt())
    d.ToLocalTime()
    return pad2(d.GetDayOfMonth()) + "/" + pad2(d.GetMonth()) + "/" + d.GetYear().ToStr()
end function

' Categorias ficam vazias e marcadas com "lazy": os itens vêm quando abrir
function categoryRoot(action as String) as Object
    root = CreateObject("roSGNode", "ContentNode")
    names = categoryNames()
    text = httpGet(apiUrl(action, ""), 30000)
    if text = invalid then return root
    data = ParseJson(text)
    if type(data) <> "roArray" then return root
    for each c in data
        if type(c) = "roAssociativeArray"
            node = root.createChild("ContentNode")
            name = anyToStr(c.category_name).Trim()
            if name = "" then name = "Outros"
            node.title = translateCategory(name, names)
            node.addFields({ catId: anyToStr(c.category_id), lazy: true })
        end if
    end for
    return root
end function

' ---------- Itens de uma categoria ----------

sub doCategory()
    sec = m.top.section
    action = "get_live_streams"
    if sec = "movies" then action = "get_vod_streams"
    if sec = "series" then action = "get_series"
    setStage("Carregando a categoria...", -1)
    text = httpGet(apiUrl(action, "&category_id=" + m.esc.Escape(m.top.catId)), 60000)
    if text = invalid
        m.top.error = m.httpError
        return
    end if
    data = ParseJson(text)
    if type(data) <> "roArray"
        m.top.error = "O servidor mandou uma resposta que a TV não entendeu para esta categoria."
        return
    end if

    favSet = {}
    if sec = "live"
        for each f in m.top.favorites
            if type(f) = "roAssociativeArray" and f.u <> invalid then favSet[f.u] = true
        end for
    end if
    favLoc = {}
    rootIdx = -1
    if m.top.target <> invalid and m.top.target.rootIdx <> invalid then rootIdx = m.top.target.rootIdx

    node = CreateObject("roSGNode", "ContentNode")
    for each it in data
        if type(it) = "roAssociativeArray"
            item = node.createChild("ContentNode")
            item.title = anyToStr(it.name).Trim()
            if sec = "live"
                item.url = m.base + "/live/" + m.cred + anyToStr(it.stream_id) + ".ts"
                item.hdPosterUrl = anyToStr(it.stream_icon)
                if favSet.DoesExist(item.url)
                    item.addFields({ isFav: true })
                    favLoc[item.url] = [rootIdx, node.getChildCount() - 1]
                end if
            else if sec = "movies"
                ext = anyToStr(it.container_extension)
                if ext = "" then ext = "mp4"
                item.url = m.base + "/movie/" + m.cred + anyToStr(it.stream_id) + "." + ext
                item.hdPosterUrl = anyToStr(it.stream_icon)
                item.shortDescriptionLine2 = metaLine(anyToStr(it.rating), "", "")
            else
                item.hdPosterUrl = anyToStr(it.cover)
                item.description = anyToStr(it.plot)
                item.shortDescriptionLine2 = metaLine(anyToStr(it.rating), anyToStr(it.releaseDate), anyToStr(it.genre))
                item.HDBackgroundImageUrl = firstBackdrop(it.backdrop_path)
                item.addFields({ seriesId: anyToStr(it.series_id) })
            end if
        end if
    end for
    m.top.favLoc = favLoc
    m.top.result = node
end sub

' "Nota 7,4  ·  2021  ·  Drama" (a fonte do Roku não tem o caractere de estrela)
function metaLine(rating as String, date as String, genre as String) as String
    parts = []
    r = rating.Trim()
    if r <> "" and r <> "0" and r <> "0.0" then parts.Push("Nota " + r.Replace(".", ","))
    if Len(date) >= 4 and Left(date, 4).ToInt() > 1900 then parts.Push(Left(date, 4))
    if genre.Trim() <> "" then parts.Push(genre.Trim())
    return parts.Join("  ·  ")
end function

function firstBackdrop(v as Dynamic) as String
    if type(v) = "roArray"
        if v.Count() > 0 then return anyToStr(v[0])
        return ""
    end if
    return anyToStr(v)
end function

' ---------- Episódios de uma série ----------

sub doSeries()
    setStage("Carregando episódios...", -1)
    text = httpGet(apiUrl("get_series_info", "&series_id=" + m.esc.Escape(m.top.seriesId)), 60000)
    if text = invalid
        m.top.error = m.httpError
        return
    end if
    data = ParseJson(text)
    if type(data) <> "roAssociativeArray"
        m.top.error = "O servidor mandou uma resposta que a TV não entendeu para esta série."
        return
    end if

    show = CreateObject("roSGNode", "ContentNode")
    cover = ""
    info = data.info
    if type(info) = "roAssociativeArray"
        show.title = anyToStr(info.name)
        cover = anyToStr(info.cover)
        show.hdPosterUrl = cover
        show.description = anyToStr(info.plot)
        show.shortDescriptionLine2 = metaLine(anyToStr(info.rating), anyToStr(info.releaseDate), anyToStr(info.genre))
        show.HDBackgroundImageUrl = firstBackdrop(info.backdrop_path)
    end if
    show.addFields({ seriesId: m.top.seriesId })

    ' "episodes" vem como { "1": [...], "2": [...] } ou como lista de listas
    seasons = []
    eps = data.episodes
    if type(eps) = "roAssociativeArray"
        for each k in eps
            if type(eps[k]) = "roArray" then seasons.Push({ n: k.ToInt(), list: eps[k] })
        end for
    else if type(eps) = "roArray"
        for each list in eps
            if type(list) = "roArray" and list.Count() > 0
                seasons.Push({ n: anyToStr(list[0].season).ToInt(), list: list })
            end if
        end for
    end if
    seasons.SortBy("n")

    epRegex = CreateObject("roRegex", "[Ss](\d{1,2})[\s._-]*[Ee](\d{1,3})(.*)$", "")
    for each s in seasons
        for each ep in s.list
            if type(ep) = "roAssociativeArray"
                num = anyToStr(ep.episode_num).ToInt()
                title = anyToStr(ep.title).Trim()
                mt = epRegex.Match(title)
                if mt.Count() > 0 then title = trimSeparators(mt[3])
                if title = "" then title = "Episódio " + num.ToStr()

                e = show.createChild("ContentNode")
                e.title = title
                e.shortDescriptionLine1 = "T" + s.n.ToStr() + " · E" + pad2(num)
                ext = anyToStr(ep.container_extension)
                if ext = "" then ext = "mp4"
                e.url = m.base + "/series/" + m.cred + anyToStr(ep.id) + "." + ext
                e.hdPosterUrl = cover
                epInfo = ep.info
                if type(epInfo) = "roAssociativeArray"
                    img = anyToStr(epInfo.movie_image)
                    if img <> "" then e.hdPosterUrl = img
                    e.shortDescriptionLine2 = durationText(anyToStr(epInfo.duration))
                    e.description = anyToStr(epInfo.plot)
                end if
            end if
        end for
    end for
    if show.getChildCount() = 0
        m.top.error = "Esta série ainda não tem episódios no servidor."
        return
    end if
    m.top.result = show
end sub

function trimSeparators(s as String) as String
    t = s.Trim()
    while Len(t) > 0 and Instr(1, "-:|._", Left(t, 1)) > 0
        t = Mid(t, 2).Trim()
    end while
    return t
end function

' "00:42:10" -> "42 min"; "01:05:00" -> "1h 05min"
function durationText(d as String) as String
    parts = d.Split(":")
    if parts.Count() <> 3 then return ""
    h = parts[0].ToInt()
    mins = parts[1].ToInt()
    if h > 0 then return h.ToStr() + "h " + pad2(mins) + "min"
    if mins > 0 then return mins.ToStr() + " min"
    return ""
end function
