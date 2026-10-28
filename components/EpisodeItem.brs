sub init()
    m.bg = m.top.findNode("bg")
    m.code = m.top.findNode("code")
    m.title = m.top.findNode("title")
end sub

sub onContent()
    c = m.top.itemContent
    if c = invalid then return
    m.code.text = c.shortDescriptionLine1
    m.title.text = c.title
end sub

sub onFocus()
    focused = m.top.focusPercent > 0.5 and m.top.listHasFocus
    if focused
        m.bg.blendColor = "0x5B8CFFFF"
        m.code.color = "0xFFFFFFFF"
        m.title.color = "0xFFFFFFFF"
    else
        m.bg.blendColor = "0x19212CFF"
        m.code.color = "0x5B8CFFFF"
        m.title.color = "0xAEB9C6FF"
    end if
end sub
