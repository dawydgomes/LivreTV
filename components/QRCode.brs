' QR Code em modo byte, correção L, versões 1 a 5 (até 106 caracteres).
' Segue a norma ISO/IEC 18004; nessas versões há um único bloco de dados.

sub onText()
    m.top.removeChildrenIndex(m.top.getChildCount(), 0)
    q = qrMatrix(m.top.text)
    if q = invalid then return

    n = q.Count()
    total = n + 8   ' 4 módulos de margem branca em cada lado
    px = m.top.boxSize \ total
    full = px * total
    off = (m.top.boxSize - full) \ 2

    bg = m.top.createChild("Rectangle")
    bg.translation = [off, off]
    bg.width = full
    bg.height = full
    bg.color = "0xFFFFFFFF"

    ' Um retângulo por trecho escuro de cada linha
    for y = 0 to n - 1
        x = 0
        while x < n
            if q[y][x] = 1
                start = x
                while x < n and q[y][x] = 1
                    x = x + 1
                end while
                r = m.top.createChild("Rectangle")
                r.translation = [off + (4 + start) * px, off + (4 + y) * px]
                r.width = (x - start) * px
                r.height = px
                r.color = "0x000000FF"
            else
                x = x + 1
            end if
        end while
    end for
end sub

function qrMatrix(text as String) as Dynamic
    bytes = CreateObject("roByteArray")
    bytes.FromAsciiString(text)
    n = bytes.Count()

    ' [total de codewords, codewords de correção] por versão, nível L
    specs = [invalid, [26, 7], [44, 10], [70, 15], [100, 20], [134, 26]]
    version = 0
    for v = 1 to 5
        if n + 2 <= specs[v][0] - specs[v][1]
            version = v
            exit for
        end if
    end for
    if version = 0 then return invalid
    dataCount = specs[version][0] - specs[version][1]

    ' Modo byte (0100), tamanho em 8 bits, dados, terminador e enchimento
    bits = []
    qrAppendBits(bits, 4, 4)
    qrAppendBits(bits, n, 8)
    for i = 0 to n - 1
        qrAppendBits(bits, bytes[i], 8)
    end for
    term = dataCount * 8 - bits.Count()
    if term > 4 then term = 4
    qrAppendBits(bits, 0, term)
    while bits.Count() mod 8 <> 0
        bits.Push(0)
    end while
    codewords = []
    for i = 0 to bits.Count() - 1 step 8
        b = 0
        for j = 0 to 7
            b = b * 2 + bits[i + j]
        end for
        codewords.Push(b)
    end for
    pad = &hEC
    while codewords.Count() < dataCount
        codewords.Push(pad)
        pad = &hEC + &h11 - pad
    end while
    codewords.Append(qrReedSolomon(codewords, specs[version][1]))

    qr = qrNewMatrix(17 + 4 * version)
    qrDrawFunctionPatterns(qr)
    qrDrawCodewords(qr, codewords)

    ' Escolhe a máscara com menor penalidade
    best = 0
    bestScore = -1
    for mask = 0 to 7
        qrApplyMask(qr, mask)
        qrDrawFormatBits(qr, mask)
        score = qrPenalty(qr)
        if bestScore < 0 or score < bestScore
            best = mask
            bestScore = score
        end if
        qrApplyMask(qr, mask)   ' desfaz (XOR)
    end for
    qrApplyMask(qr, best)
    qrDrawFormatBits(qr, best)
    return qr.mods
end function

function qrXor(a as Integer, b as Integer) as Integer
    return (a or b) - (a and b)
end function

sub qrAppendBits(bits as Object, value as Integer, count as Integer)
    for i = count - 1 to 0 step -1
        bits.Push((value >> i) and 1)
    end for
end sub

' ---------- Reed-Solomon em GF(256), polinômio 0x11D ----------

function qrMul(a as Integer, b as Integer) as Integer
    if a = 0 or b = 0 then return 0
    gf = m.qrGf
    return gf.exp[gf.log[a] + gf.log[b]]
end function

function qrReedSolomon(data as Object, degree as Integer) as Object
    if m.qrGf = invalid
        gfExp = []
        gfLog = []
        for i = 0 to 255
            gfLog.Push(0)
        end for
        x = 1
        for i = 0 to 254
            gfExp.Push(x)
            gfLog[x] = i
            x = x * 2
            if x >= 256 then x = qrXor(x, &h11D)
        end for
        for i = 0 to 254
            gfExp.Push(gfExp[i])
        end for
        m.qrGf = { exp: gfExp, log: gfLog }
    end if

    ' Polinômio gerador (sem o coeficiente do maior grau, que é 1)
    gen = []
    for i = 1 to degree - 1
        gen.Push(0)
    end for
    gen.Push(1)
    root = 1
    for i = 0 to degree - 1
        for j = 0 to degree - 1
            gen[j] = qrMul(gen[j], root)
            if j + 1 < degree then gen[j] = qrXor(gen[j], gen[j + 1])
        end for
        root = qrMul(root, 2)
    end for

    result = []
    for i = 1 to degree
        result.Push(0)
    end for
    for each b in data
        factor = qrXor(b, result[0])
        result.Shift()
        result.Push(0)
        for i = 0 to degree - 1
            result[i] = qrXor(result[i], qrMul(gen[i], factor))
        end for
    end for
    return result
end function

' ---------- Matriz ----------

function qrNewMatrix(size as Integer) as Object
    mods = []
    fn = []
    for y = 0 to size - 1
        row = []
        frow = []
        for x = 0 to size - 1
            row.Push(0)
            frow.Push(false)
        end for
        mods.Push(row)
        fn.Push(frow)
    end for
    return { size: size, mods: mods, fn: fn }
end function

sub qrSetFn(qr as Object, x as Integer, y as Integer, dark as Boolean)
    if dark
        qr.mods[y][x] = 1
    else
        qr.mods[y][x] = 0
    end if
    qr.fn[y][x] = true
end sub

sub qrDrawFunctionPatterns(qr as Object)
    size = qr.size
    for i = 0 to size - 1
        qrSetFn(qr, 6, i, i mod 2 = 0)
        qrSetFn(qr, i, 6, i mod 2 = 0)
    end for
    qrDrawFinder(qr, 3, 3)
    qrDrawFinder(qr, size - 4, 3)
    qrDrawFinder(qr, 3, size - 4)
    ' Da versão 2 à 6 existe só um padrão de alinhamento
    if size > 21
        c = size - 7
        for dy = -2 to 2
            for dx = -2 to 2
                qrSetFn(qr, c + dx, c + dy, qrMax(Abs(dx), Abs(dy)) <> 1)
            end for
        end for
    end if
    qrDrawFormatBits(qr, 0)   ' reserva a área; o valor real vem depois
end sub

function qrMax(a as Integer, b as Integer) as Integer
    if a > b then return a
    return b
end function

sub qrDrawFinder(qr as Object, cx as Integer, cy as Integer)
    for dy = -4 to 4
        for dx = -4 to 4
            x = cx + dx
            y = cy + dy
            if x >= 0 and x < qr.size and y >= 0 and y < qr.size
                d = qrMax(Abs(dx), Abs(dy))
                qrSetFn(qr, x, y, d <> 2 and d <> 4)
            end if
        end for
    end for
end sub

sub qrDrawFormatBits(qr as Object, mask as Integer)
    data = 8 + mask   ' nível L = 01, seguido dos 3 bits da máscara
    crc = data
    for i = 1 to 10
        crc = qrXor(crc * 2, (crc >> 9) * &h537)
    end for
    bits = qrXor(data * 1024 + crc, &h5412)
    size = qr.size

    for i = 0 to 5
        qrSetFn(qr, 8, i, qrBit(bits, i))
    end for
    qrSetFn(qr, 8, 7, qrBit(bits, 6))
    qrSetFn(qr, 8, 8, qrBit(bits, 7))
    qrSetFn(qr, 7, 8, qrBit(bits, 8))
    for i = 9 to 14
        qrSetFn(qr, 14 - i, 8, qrBit(bits, i))
    end for
    for i = 0 to 7
        qrSetFn(qr, size - 1 - i, 8, qrBit(bits, i))
    end for
    for i = 8 to 14
        qrSetFn(qr, 8, size - 15 + i, qrBit(bits, i))
    end for
    qrSetFn(qr, 8, size - 8, true)
end sub

function qrBit(value as Integer, i as Integer) as Boolean
    return ((value >> i) and 1) = 1
end function

sub qrDrawCodewords(qr as Object, codewords as Object)
    size = qr.size
    total = codewords.Count() * 8
    i = 0
    col = size - 1
    while col >= 1
        if col = 6 then col = 5
        upward = ((col + 1) and 2) = 0
        for vert = 0 to size - 1
            for j = 0 to 1
                x = col - j
                if upward
                    y = size - 1 - vert
                else
                    y = vert
                end if
                if not qr.fn[y][x] and i < total
                    qr.mods[y][x] = (codewords[i >> 3] >> (7 - (i and 7))) and 1
                    i = i + 1
                end if
            end for
        end for
        col = col - 2
    end while
end sub

sub qrApplyMask(qr as Object, mask as Integer)
    size = qr.size
    for y = 0 to size - 1
        for x = 0 to size - 1
            if not qr.fn[y][x]
                if mask = 0
                    inv = (x + y) mod 2 = 0
                else if mask = 1
                    inv = y mod 2 = 0
                else if mask = 2
                    inv = x mod 3 = 0
                else if mask = 3
                    inv = (x + y) mod 3 = 0
                else if mask = 4
                    inv = (x \ 3 + y \ 2) mod 2 = 0
                else if mask = 5
                    inv = (x * y) mod 2 + (x * y) mod 3 = 0
                else if mask = 6
                    inv = ((x * y) mod 2 + (x * y) mod 3) mod 2 = 0
                else
                    inv = ((x + y) mod 2 + (x * y) mod 3) mod 2 = 0
                end if
                if inv then qr.mods[y][x] = 1 - qr.mods[y][x]
            end if
        end for
    end for
end sub

' Penalidade da norma: sequências longas, blocos 2x2, padrões parecidos
' com os de posição e desequilíbrio entre módulos claros e escuros
function qrPenalty(qr as Object) as Integer
    size = qr.size
    q = qr.mods
    score = 0
    dark = 0
    for a = 0 to size - 1
        rowRun = 1
        colRun = 1
        for b = 0 to size - 1
            dark = dark + q[a][b]
            if b > 0
                if q[a][b] = q[a][b - 1]
                    rowRun = rowRun + 1
                    if rowRun = 5
                        score = score + 3
                    else if rowRun > 5
                        score = score + 1
                    end if
                else
                    rowRun = 1
                end if
                if q[b][a] = q[b - 1][a]
                    colRun = colRun + 1
                    if colRun = 5
                        score = score + 3
                    else if colRun > 5
                        score = score + 1
                    end if
                else
                    colRun = 1
                end if
            end if
            if a > 0 and b > 0
                c = q[a][b]
                if c = q[a - 1][b] and c = q[a][b - 1] and c = q[a - 1][b - 1] then score = score + 3
            end if
            if b + 10 < size
                if qrFinderLike(q, a, b, true) then score = score + 40
                if qrFinderLike(q, a, b, false) then score = score + 40
            end if
        end for
    end for
    total = size * size
    k = Abs(dark * 20 - total * 10)
    score = score + ((k + total - 1) \ total - 1) * 10
    return score
end function

' 1011101 com quatro módulos claros antes ou depois, numa linha ou coluna
function qrFinderLike(q as Object, a as Integer, b as Integer, horiz as Boolean) as Boolean
    p1 = [1, 0, 1, 1, 1, 0, 1, 0, 0, 0, 0]
    p2 = [0, 0, 0, 0, 1, 0, 1, 1, 1, 0, 1]
    ok1 = true
    ok2 = true
    for i = 0 to 10
        if horiz
            v = q[a][b + i]
        else
            v = q[b + i][a]
        end if
        if v <> p1[i] then ok1 = false
        if v <> p2[i] then ok2 = false
        if not ok1 and not ok2 then return false
    end for
    return true
end function
