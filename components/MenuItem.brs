sub init()
    m.bg = m.top.findNode("bg")
    m.icon = m.top.findNode("icon")
    m.title = m.top.findNode("title")
    m.value = m.top.findNode("value")
    m.content = invalid
end sub

sub onContent()
    ' Os itens são reciclados na rolagem: solta o conteúdo anterior
    if m.content <> invalid then m.content.unobserveFieldScoped("shortDescriptionLine1")
    c = m.top.itemContent
    m.content = c
    if c = invalid then return
    ' O valor muda quando o usuário edita um campo do login
    c.observeFieldScoped("shortDescriptionLine1", "onValueChanged")
    m.icon.uri = c.hdPosterUrl
    m.title.text = c.title
    onValueChanged()
end sub

sub onValueChanged()
    if m.content <> invalid then m.value.text = m.content.shortDescriptionLine1
    onLayout()
end sub

sub onLayout()
    w = m.top.width
    h = m.top.height
    if w <= 0 or h <= 0 then return
    m.bg.width = w
    m.bg.height = h
    m.icon.translation = [28, (h - 36) / 2]
    m.title.translation = [88, 0]
    m.title.height = h
    m.value.height = h
    if m.value.text = ""
        m.title.width = w - 116
    else
        ' Nome à esquerda, valor à direita (cortado com "..." se não couber)
        m.title.width = (w - 116) * 0.42
        m.value.translation = [88 + m.title.width + 16, 0]
        m.value.width = w - m.value.translation[0] - 28
    end if
end sub

sub onFocus()
    focused = m.top.focusPercent > 0.5 and m.top.listHasFocus
    if focused
        m.bg.blendColor = "0x17A2D8FF"
        m.icon.blendColor = "0xFFFFFFFF"
        m.title.color = "0xFFFFFFFF"
        m.value.color = "0xE6F6FCFF"
    else
        m.bg.blendColor = "0x18202AFF"
        m.icon.blendColor = "0x17A2D8FF"
        m.title.color = "0xB3BDC9FF"
        m.value.color = "0x6E7A89FF"
    end if
end sub
