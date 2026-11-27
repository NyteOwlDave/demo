Sub CircleFilled (x, y, r, c)
    Let rr = r * r
    For j = y - r To y + r
        Let dy = j - y
        Let k = Sqr(Abs(rr - dy * dy))
        Let x1 = x - k
        Let x2 = x + k
        Line (x1, j)-(x2, j), c
    Next j
End Sub
