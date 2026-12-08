sub init()
    m.bg = m.top.findNode("bg")
    m.code = m.top.findNode("code")
    m.title = m.top.findNode("title")
    m.duration = m.top.findNode("duration")
end sub

sub onContent()
    c = m.top.itemContent
    if c = invalid then return
    m.code.text = c.shortDescriptionLine1
    m.title.text = c.title
    m.duration.text = c.shortDescriptionLine2
end sub

sub onFocus()
    focused = m.top.focusPercent > 0.5 and m.top.listHasFocus
    if focused
        m.bg.blendColor = "0x17A2D8FF"
        m.code.color = "0xFFFFFFFF"
        m.title.color = "0xFFFFFFFF"
        m.duration.color = "0xE6F6FCFF"
    else
        m.bg.blendColor = "0x18202AFF"
        m.code.color = "0x17A2D8FF"
        m.title.color = "0xB3BDC9FF"
        m.duration.color = "0x6E7A89FF"
    end if
end sub
