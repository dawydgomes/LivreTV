' Funções auxiliares compartilhadas pelos componentes.

function hasText(v as Dynamic) as Boolean
    if v = invalid then return false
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
