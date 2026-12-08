sub init()
    m.placeholder = m.top.findNode("placeholder")
    m.art = m.top.findNode("art")
    m.ring = m.top.findNode("ring")
    m.badge = m.top.findNode("badge")
    m.badgeText = m.top.findNode("badgeText")
    m.title = m.top.findNode("title")
end sub

sub onContent()
    c = m.top.itemContent
    if c = invalid then return
    m.title.text = c.title
    m.art.uri = c.hdPosterUrl
    ' Série = nó com episódios dentro, ou série Xtream (episódios vêm ao abrir)
    episodes = c.getChildCount()
    m.badge.visible = episodes > 0
    if episodes > 0
        m.badgeText.text = episodes.ToStr() + " ep."
        m.placeholder.uri = iconUri("video_library")
    else if c.hasField("seriesId")
        m.placeholder.uri = iconUri("video_library")
    else
        m.placeholder.uri = iconUri("movie")
    end if
end sub

sub onFocus()
    p = m.top.focusPercent
    if m.top.gridHasFocus
        m.ring.opacity = p
    else
        m.ring.opacity = p * 0.35
    end if
    if p > 0.5 and m.top.gridHasFocus
        m.title.color = "0xFFFFFFFF"
    else
        m.title.color = "0xB3BDC9FF"
    end if
end sub
