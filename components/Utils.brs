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

function countText(n as Integer) as String
    if n = 1 then return "1 canal"
    return n.ToStr() + " canais"
end function

function logoOr(url as Dynamic) as String
    if hasText(url) then return url
    return "pkg:/images/tv.png"
end function
