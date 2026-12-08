sub init()
    m.top.layoutDirection = "horiz"
    m.top.vertAlignment = "center"
    m.keyFont = makeFont("font:BoldSystemFontFile", 20)
    m.textFont = makeFont("font:SystemFontFile", 24)
end sub

sub onHints()
    m.top.removeChildrenIndex(m.top.getChildCount(), 0)
    spacings = []
    for each h in m.top.hints
        m.top.appendChild(makeChip(h))
        label = CreateObject("roSGNode", "Label")
        label.text = h.text
        label.font = m.textFont
        label.color = "0x8C97A6FF"
        m.top.appendChild(label)
        spacings.Push(10)
        spacings.Push(36)
    end for
    m.top.itemSpacings = spacings
end sub

function makeChip(h as Object) as Object
    chip = CreateObject("roSGNode", "Group")
    bg = chip.createChild("Poster")
    bg.uri = "pkg:/images/round.9.png"
    bg.blendColor = "0x222C38FF"
    bg.height = 40
    if hasText(h.icon)
        bg.width = 44
        icon = chip.createChild("Poster")
        icon.uri = iconUri(h.icon)
        icon.width = 28
        icon.height = 28
        icon.translation = [8, 6]
        icon.blendColor = "0xF2F5F8FF"
    else
        bg.width = 60
        key = chip.createChild("Label")
        key.text = h.key
        key.font = m.keyFont
        key.color = "0xF2F5F8FF"
        key.width = 60
        key.height = 40
        key.horizAlign = "center"
        key.vertAlign = "center"
    end if
    return chip
end function
