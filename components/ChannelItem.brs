sub init()
    m.ring = m.top.findNode("ring")
    m.logo = m.top.findNode("logo")
    m.name = m.top.findNode("name")
    m.fav = m.top.findNode("fav")
    m.content = invalid
end sub

sub onContent()
    ' Os cartões são reciclados durante a rolagem: solta o canal anterior
    if m.content <> invalid then m.content.unobserveFieldScoped("isFav")
    c = m.top.itemContent
    m.content = c
    if c = invalid then return

    if not c.hasField("isFav") then c.addFields({ isFav: false })
    c.observeFieldScoped("isFav", "onFavChanged")
    m.name.text = c.title
    m.logo.uri = logoOr(c.hdPosterUrl)
    onFavChanged()
end sub

sub onFavChanged()
    if m.content <> invalid then m.fav.visible = m.content.isFav
end sub

sub onFocus()
    p = m.top.focusPercent
    if m.top.gridHasFocus
        m.ring.opacity = p
    else
        m.ring.opacity = p * 0.35
    end if
    if p > 0.5 and m.top.gridHasFocus
        m.name.color = "0xFFFFFFFF"
    else
        m.name.color = "0xAEB9C6FF"
    end if
end sub
