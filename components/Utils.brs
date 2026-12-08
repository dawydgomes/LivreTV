' Funções auxiliares compartilhadas pelos componentes.

function hasText(v as Dynamic) as Boolean
    if v = invalid then return false
    if GetInterface(v, "ifString") = invalid then return false
    return Len(v) > 0
end function

function regRead(key as String) as Dynamic
    sec = CreateObject("roRegistrySection", "LivreTV")
    if sec.Exists(key) then return sec.Read(key)
    return invalid
end function

sub regWrite(key as String, value as String)
    sec = CreateObject("roRegistrySection", "LivreTV")
    sec.Write(key, value)
    sec.Flush()
end sub

function pad2(n as Integer) as String
    s = n.ToStr()
    if Len(s) < 2 then s = "0" + s
    return s
end function

' 1204 -> "1.204"
function formatCount(n as Integer) as String
    s = n.ToStr()
    out = ""
    while Len(s) > 3
        out = "." + Right(s, 3) + out
        s = Left(s, Len(s) - 3)
    end while
    return s + out
end function

function pluralCount(n as Integer, singular as String, plural as String) as String
    if n = 1 then return "1 " + singular
    return formatCount(n) + " " + plural
end function

' 12582912 -> "12,0 MB"
function formatMb(bytes as Double) as String
    tenths = Int(bytes / 104857.6)
    return (tenths \ 10).ToStr() + "," + (tenths mod 10).ToStr() + " MB"
end function

function logoOr(url as Dynamic) as String
    if hasText(url) then return url
    return "pkg:/images/tv.png"
end function

' Ícones Material Symbols Rounded gerados por scripts/gerar-icones.mjs
function iconUri(name as String) as String
    return "pkg:/images/icons/" + name + ".png"
end function

function makeFont(uri as String, size as Integer) as Object
    f = CreateObject("roSGNode", "Font")
    f.uri = uri
    f.size = size
    return f
end function

' Qualquer valor do JSON (número, texto, invalid) como texto
function anyToStr(v as Dynamic) as String
    if v = invalid then return ""
    t = type(v)
    if t = "String" or t = "roString" then return v
    if t = "Integer" or t = "roInteger" or t = "LongInteger" or t = "roLongInteger" then return v.ToStr()
    if t = "Float" or t = "roFloat" or t = "Double" or t = "roDouble"
        if v = Int(v) then return Int(v).ToStr()
        return Str(v).Trim()
    end if
    if t = "Boolean" or t = "roBoolean"
        if v then return "1"
        return "0"
    end if
    return ""
end function

' ---------- Nomes de categoria ----------

' Listas públicas (iptv-org, iptv-com) usam categorias em inglês.
' A busca na tabela não diferencia maiúsculas de minúsculas.
function categoryNames() as Object
    return {
        "animation": "Animação", "auto": "Automóveis", "business": "Negócios", "cartoons": "Desenhos",
        "classic": "Clássicos", "comedy": "Comédia", "cooking": "Culinária", "culture": "Cultura",
        "documentary": "Documentários", "documentaries": "Documentários", "education": "Educação",
        "entertainment": "Entretenimento", "family": "Família", "general": "Geral", "interactive": "Interativos",
        "kids": "Infantil", "legislative": "Legislativo", "lifestyle": "Estilo de vida", "local": "Locais",
        "movies": "Filmes", "music": "Música", "news": "Notícias", "other": "Outros", "others": "Outros",
        "outdoor": "Ao ar livre", "public": "Serviço público", "regional": "Regionais", "relax": "Relaxar",
        "religion": "Religião", "religious": "Religião", "science": "Ciência", "series": "Séries",
        "shop": "Compras", "shopping": "Compras", "sport": "Esportes", "sports": "Esportes",
        "travel": "Viagem", "weather": "Clima", "undefined": "Sem categoria", "uncategorized": "Sem categoria",
        "xxx": "Adulto"
    }
end function

function translateCategory(name as String, names as Object) as String
    t = names[name]
    if t <> invalid then return t
    return name
end function

' ---------- Lista atual (M3U ou login Xtream) ----------
' { type: "m3u", url, name }                     link ou arquivo enviado pelo celular
' { type: "xtream", server, user, pass, m3u }    servidor + usuário + senha (ou código)

function loadSource() as Dynamic
    raw = regRead("source")
    if raw <> invalid
        s = ParseJson(raw)
        if type(s) = "roAssociativeArray" and hasText(s.type) then return s
    end if
    ' Versões anteriores guardavam só o endereço da lista
    url = regRead("playlist")
    if hasText(url)
        name = regRead("playlistName")
        if name = invalid then name = ""
        return { type: "m3u", url: url, name: name }
    end if
    return invalid
end function

' Grava como lista atual e põe no topo de "Minhas listas"
sub saveSource(s as Object)
    regWrite("source", FormatJson(s))
    key = sourceKey(s)
    list = [s]
    for each old in savedSources()
        if sourceKey(old) <> key and list.Count() < 6 then list.Push(old)
    end for
    regWrite("sources", FormatJson(list))
end sub

function savedSources() as Object
    raw = regRead("sources")
    if raw <> invalid
        data = ParseJson(raw)
        if type(data) = "roArray" then return data
    end if
    cur = loadSource()
    if cur <> invalid then return [cur]
    return []
end function

function sourceKey(s as Object) as String
    if s.type = "xtream" then return "x|" + LCase(s.server) + "|" + s.user
    return "m|" + s.url
end function

function isHttpUrl(url as Dynamic) as Boolean
    if not hasText(url) then return false
    return LCase(Left(url, 4)) = "http" and Instr(1, url, "://") > 0 and Len(url) > 10
end function

' Texto curto para mostrar a lista (sem a senha)
function sourceLabel(s as Dynamic) as String
    if s = invalid then return ""
    if s.type = "xtream" then return s.user + "  @  " + hostOf(s.server)
    if isHttpUrl(s.url) then return s.url
    name = s.name
    if not hasText(name) then name = "lista.m3u"
    return "Arquivo enviado pelo celular: " + name
end function

function sourceKindLabel(s as Dynamic) as String
    if s = invalid then return ""
    if s.type = "xtream" then return "Login Xtream (servidor, usuário e senha)"
    if isHttpUrl(s.url) then return "Link da lista M3U"
    return "Arquivo M3U"
end function

' "http://exemplo.com:8080/get.php?..." -> "exemplo.com:8080"
function hostOf(url as String) as String
    u = url
    p = Instr(1, u, "://")
    if p > 0 then u = Mid(u, p + 3)
    slash = Instr(1, u, "/")
    if slash > 0 then u = Left(u, slash - 1)
    at = Instr(1, u, "@")
    if at > 0 then u = Mid(u, at + 1)
    return u
end function

' Deixa o endereço do servidor como "http://host:porta" (aceita sem http://)
function normalizeServer(raw as String) as String
    s = raw.Trim()
    if s = "" then return ""
    if Instr(1, s, "://") = 0 then s = "http://" + s
    ' Corta qualquer página do painel colada junto (get.php, player_api.php...)
    for each page in ["/get.php", "/player_api.php", "/panel_api.php", "/xmltv.php", "/c/"]
        p = Instr(1, LCase(s), page)
        if p > 0 then s = Left(s, p - 1)
    end for
    q = Instr(1, s, "?")
    if q > 0 then s = Left(s, q - 1)
    while Right(s, 1) = "/"
        s = Left(s, Len(s) - 1)
    end while
    return s
end function

function queryParam(url as String, key as String) as String
    q = Instr(1, url, "?")
    if q = 0 then return ""
    for each pair in Mid(url, q + 1).Split("&")
        eq = Instr(1, pair, "=")
        if eq > 0 and LCase(Left(pair, eq - 1)) = key
            return CreateObject("roUrlTransfer").Unescape(Mid(pair, eq + 1))
        end if
    end for
    return ""
end function

' Link M3U de painel Xtream (get.php?username=...&password=...) vira login,
' que carrega bem mais rápido: categorias primeiro, itens só quando abre.
function xtreamFromUrl(url as String) as Dynamic
    if not isHttpUrl(url) then return invalid
    lo = LCase(url)
    if Instr(1, lo, "/get.php?") = 0 and Instr(1, lo, "/player_api.php?") = 0 then return invalid
    user = queryParam(url, "username")
    pass = queryParam(url, "password")
    if user = "" or pass = "" then return invalid
    return { type: "xtream", server: normalizeServer(url), user: user, pass: pass, m3u: url }
end function

function newXtreamSource(server as String, user as String, pass as String) as Object
    return { type: "xtream", server: normalizeServer(server), user: user.Trim(), pass: pass.Trim(), m3u: "" }
end function

function newM3uSource(url as String) as Object
    x = xtreamFromUrl(url)
    if x <> invalid then return x
    return { type: "m3u", url: url, name: "" }
end function
