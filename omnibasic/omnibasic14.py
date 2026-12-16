"""
Omni BASIC - every 1980s home computer's BASIC, in one free program.

Pick a computer - TRS-80 Color Computer, TRS-80 Model I, Commodore 64,
Apple II, Sinclair ZX Spectrum, TI-99/4A or IBM PC (GW-BASIC) - and you get its look,
its prompt and its colors. The BASIC underneath understands all their
dialects at once: CLS or HOME, PRINT or ?, WHILE/WEND, DEF FN, and so on.

  * Free, nothing to install (no pip) - just Python.
  * Voice typing (switch it on and off at the top): say
    "ten print hello world" and it types   10 PRINT "HELLO WORLD"
    then say "enter" to put it in ("scratch that" erases it).
    Uses Windows' own speech recognition, listening for BASIC words only.
  * SAVE "NAME" and LOAD "NAME" keep programs in a basic_programs folder
    next to this file. Paste a whole program in and it's entered line by line.
  * Graphics and sound: CoCo Extended Color BASIC (PMODE, SCREEN, PSET, LINE,
    CIRCLE, PAINT, DRAW, PLAY, SOUND), Apple II lo-res and hi-res (GR, PLOT, HLIN, VLIN, HGR, HPLOT), Spectrum PLOT/DRAW,
    IBM PC SCREEN 1, TRS-80 SET/RESET.
  * TRANSLATE C64 (or COCO, TRS80, APPLE, SPECTRUM, TI, PC) rewrites your
    program in that computer's dialect and notes anything it can't convert.
  * Esc or the BREAK button stops a running program. Type HELP for more.
"""


























# ---------------------------------------------------------------------------
#  The BASIC interpreter itself (no windows here, so it can be tested alone).
#  This file's contents get pasted into omnibasic.py when it is built.
# ---------------------------------------------------------------------------
import math, random, re, time

KEYWORDS = {
    "PRINT", "LET", "INPUT", "IF", "THEN", "ELSE", "GOTO", "GOSUB", "RETURN", "FOR", "TO", "STEP",
    "NEXT", "DIM", "READ", "DATA", "RESTORE", "ON", "END", "STOP", "REM", "CLS", "HOME", "CLEAR",
    "WHILE", "WEND", "DEF", "FN", "RANDOMIZE", "POKE", "BEEP", "SOUND", "GET", "AND", "OR", "NOT",
    "MOD", "RUN", "LIST", "NEW", "SAVE", "LOAD", "CONT", "SLEEP", "PAUSE", "COLOR", "SWAP", "TAB",
    "SPC", "SYSTEM", "BYE", "QUIT", "LINE", "AT", "CATALOG", "DIR", "FILES", "HELP", "CALL",
    "PMODE", "SCREEN", "PCLS", "PSET", "PRESET", "CIRCLE", "PAINT", "DRAW", "PLAY", "HGR", "HGR2",
    "HCOLOR", "HPLOT", "PLOT", "TEXT", "TRANSLATE", "SET", "RESET",
    "GR", "HLIN", "VLIN", "HTAB", "VTAB", "INVERSE", "NORMAL", "FLASH", "POP", "SPEED",
}
GFX_STATEMENTS = {"PMODE", "SCREEN", "PCLS", "PSET", "PRESET", "LINE", "CIRCLE", "PAINT", "DRAW",
                  "PLAY", "SOUND", "COLOR", "HGR", "HGR2", "HCOLOR", "HPLOT", "PLOT", "TEXT", "SET", "RESET",
                  "GR", "HLIN", "VLIN"}
FUNCS = {"ABS", "INT", "FIX", "SQR", "SIN", "COS", "TAN", "ATN", "EXP", "LOG", "RND", "SGN", "LEN",
         "LEFT$", "RIGHT$", "MID$", "CHR$", "ASC", "STR$", "VAL", "INSTR", "PEEK", "INKEY$", "POS",
         "UCASE$", "LCASE$", "STRING$", "SPACE$", "TIMER", "FRE", "PI"}

TOKEN_RE = re.compile(r'''
    \s*(?:
      (?P<str>"[^"]*"?)                  |
      (?P<num>\d*\.\d+(?:E[+-]?\d+)?|\d+(?:E[+-]?\d+)?) |
      (?P<word>[A-Za-z][A-Za-z0-9]*[$%]?) |
      (?P<op><=|>=|<>|=<|=>|><|[-+*/^\\=<>(),;:?'#])
    )''', re.VERBOSE | re.IGNORECASE)


class BasicError(Exception):
    pass


def tokenize(text):
    toks, pos = [], 0
    text = text.rstrip()
    while pos < len(text):
        m = TOKEN_RE.match(text, pos)
        if not m or m.end() == pos:
            if text[pos].isspace():
                pos += 1
                continue
            raise BasicError("SYNTAX ERROR")
        pos = m.end()
        if m.group("str") is not None:
            s = m.group("str")
            toks.append(("S", s[1:-1] if s.endswith('"') and len(s) > 1 else s[1:]))
        elif m.group("num") is not None:
            toks.append(("N", float(m.group("num"))))
        elif m.group("word") is not None:
            w = m.group("word").upper()
            if w == "REM":
                toks.append(("K", "REM"))
                toks.append(("S", text[pos:].strip()))
                break
            if w == "DATA":
                toks.append(("K", "DATA"))
                toks.append(("S", text[pos:].strip()))
                break
            if w.startswith("FN") and len(w) > 2 and w not in KEYWORDS:
                toks.append(("K", "FN"))
                toks.append(("W", w[2:]))
                continue
            toks.append(("K", w) if (w in KEYWORDS or w in FUNCS) else ("W", w))
        else:
            o = m.group("op")
            o = {"=<": "<=", "=>": ">=", "><": "<>"}.get(o, o)
            if o == "'":
                toks.append(("K", "REM"))
                toks.append(("S", text[pos:].strip()))
                break
            if o == "?":
                toks.append(("K", "PRINT"))
                continue
            toks.append(("O", o))
    return toks


def fmt_num(v):
    if isinstance(v, str):
        return v
    if v == int(v) and abs(v) < 1e10:
        s = str(int(v))
    else:
        s = ("%.9g" % v).replace("e+0", "E+").replace("e-0", "E-").replace("e+", "E+").replace("e-", "E-")
        if s.startswith("0."):
            s = s[1:]
        elif s.startswith("-0."):
            s = "-" + s[2:]
    return (" " + s if v >= 0 else s) + " "


class Interpreter:
    """A friendly BASIC that understands the common dialects of the 1980s."""

    def __init__(self, io):
        self.io = io                 # needs: write(text), clear(), bell(), keys (list), gfx, show_graphics(on), tones(list)
        self.dialect = "coco"        # which computer's habits to follow where they differ
        self.last_point = (0, 0)
        self.play_state = {"O": 2, "L": 4, "T": 2}
        self.program = {}            # line number -> source text
        self.reset_vars()
        self.running = False
        self.waiting = None          # an INPUT waiting for a typed line
        self.cont_pc = None

    # ----------------------------------------------------------- state --
    def reset_vars(self):
        self.vars, self.arrays, self.fns = {}, {}, {}
        self.memory = bytearray(65536)
        self.for_stack, self.gosub_stack = [], []
        self.data, self.data_ptr = [], 0
        self.column = 0

    def compile(self):
        self.lines = []              # [(number, [statements])]
        self.index = {}
        self.data = []
        for n in sorted(self.program):
            stmts = self.parse_line(self.program[n])
            self.index[n] = len(self.lines)
            self.lines.append((n, stmts))
            for kind, toks in stmts:
                if kind == "DATA":
                    self.data += split_data(toks[0][1] if toks else "")

    def parse_line(self, text):
        return self.split_statements(tokenize(text))

    def split_statements(self, toks):
        stmts, cur, i = [], [], 0
        while i < len(toks):
            t = toks[i]
            if t == ("O", ":"):
                if cur:
                    stmts.append(self.make_stmt(cur))
                cur = []
                i += 1
                continue
            if t == ("K", "IF") and not cur:
                stmts += self.make_if(toks[i:])
                return stmts
            cur.append(t)
            i += 1
        if cur:
            stmts.append(self.make_stmt(cur))
        return stmts

    def make_if(self, toks):
        # IF cond THEN a : b ELSE c : d  ->  IF(skip) a b JUMPLINE c d
        depth, j = 0, 1
        while j < len(toks) and toks[j] not in (("K", "THEN"), ("K", "GOTO")):
            j += 1
        if j >= len(toks):
            raise BasicError("SYNTAX ERROR")
        cond = toks[1:j]
        rest = toks[j + 1:] if toks[j] == ("K", "THEN") else [("K", "GOTO")] + toks[j + 1:]
        else_at = next((k for k, t in enumerate(rest) if t == ("K", "ELSE")), None)
        then_part, else_part = (rest, []) if else_at is None else (rest[:else_at], rest[else_at + 1:])
        def branch(part):
            if part and part[0][0] == "N" and len(part) == 1:
                return [("GOTO", part)]
            return self.split_statements(part) if part else []
        then_s, else_s = branch(then_part), branch(else_part)
        out = [("IF", (cond, len(then_s) + (1 if else_s else 0)))] + then_s
        if else_s:
            out += [("ENDLINE", [])] + else_s
        return out

    def make_stmt(self, toks):
        t = toks[0]
        if t[0] == "K":
            return (t[1], toks[1:])
        if t[0] == "W":
            return ("LET", toks)      # implied LET:  X = 5
        raise BasicError("SYNTAX ERROR")

    # ------------------------------------------------------ expressions --
    def expr(self, toks, i=0):
        return self.e_or(toks, i)

    def e_or(self, t, i):
        v, i = self.e_and(t, i)
        while i < len(t) and t[i] == ("K", "OR"):
            r, i = self.e_and(t, i + 1)
            v = float(int(v) | int(r))
        return v, i

    def e_and(self, t, i):
        v, i = self.e_not(t, i)
        while i < len(t) and t[i] == ("K", "AND"):
            r, i = self.e_not(t, i + 1)
            v = float(int(v) & int(r))
        return v, i

    def e_not(self, t, i):
        if i < len(t) and t[i] == ("K", "NOT"):
            v, i = self.e_not(t, i + 1)
            return float(~int(v)), i
        return self.e_rel(t, i)

    def e_rel(self, t, i):
        v, i = self.e_add(t, i)
        while i < len(t) and t[i][0] == "O" and t[i][1] in ("=", "<>", "<", ">", "<=", ">="):
            op = t[i][1]
            r, i = self.e_add(t, i + 1)
            if isinstance(v, str) != isinstance(r, str):
                raise BasicError("TYPE MISMATCH")
            res = {"=": v == r, "<>": v != r, "<": v < r, ">": v > r, "<=": v <= r, ">=": v >= r}[op]
            v = -1.0 if res else 0.0
        return v, i

    def e_add(self, t, i):
        v, i = self.e_mul(t, i)
        while i < len(t) and t[i] in (("O", "+"), ("O", "-")):
            op = t[i][1]
            r, i = self.e_mul(t, i + 1)
            if isinstance(v, str) or isinstance(r, str):
                if op == "+" and isinstance(v, str) and isinstance(r, str):
                    v = v + r
                else:
                    raise BasicError("TYPE MISMATCH")
            else:
                v = v + r if op == "+" else v - r
        return v, i

    def e_mul(self, t, i):
        v, i = self.e_unary(t, i)
        while i < len(t) and (t[i] in (("O", "*"), ("O", "/"), ("O", "\\"), ("K", "MOD"))):
            op = t[i][1]
            r, i = self.e_unary(t, i + 1)
            if isinstance(v, str) or isinstance(r, str):
                raise BasicError("TYPE MISMATCH")
            if op != "*" and r == 0:
                raise BasicError("DIVISION BY ZERO")
            v = v * r if op == "*" else v / r if op == "/" else \
                float(int(v) // int(r)) if op == "\\" else float(int(v) % int(r))
        return v, i

    def e_unary(self, t, i):
        if i < len(t) and t[i] == ("O", "-"):
            v, i = self.e_unary(t, i + 1)
            if isinstance(v, str):
                raise BasicError("TYPE MISMATCH")
            return -v, i
        if i < len(t) and t[i] == ("O", "+"):
            return self.e_unary(t, i + 1)
        return self.e_pow(t, i)

    def e_pow(self, t, i):
        v, i = self.e_atom(t, i)
        while i < len(t) and t[i] == ("O", "^"):
            r, i = self.e_unary(t, i + 1)
            try:
                v = float(v) ** float(r)
            except Exception:
                raise BasicError("ILLEGAL FUNCTION CALL")
        return v, i

    def args(self, t, i):
        """Arguments in brackets: returns (list, next index)."""
        if i >= len(t) or t[i] != ("O", "("):
            return [], i
        i += 1
        out = []
        if i < len(t) and t[i] == ("O", ")"):
            return out, i + 1
        while True:
            v, i = self.expr(t, i)
            out.append(v)
            if i < len(t) and t[i] == ("O", ","):
                i += 1
                continue
            if i < len(t) and t[i] == ("O", ")"):
                return out, i + 1
            raise BasicError("SYNTAX ERROR")

    def e_atom(self, t, i):
        if i >= len(t):
            raise BasicError("SYNTAX ERROR")
        kind, val = t[i]
        if kind == "N":
            return val, i + 1
        if kind == "S":
            return val, i + 1
        if t[i] == ("O", "("):
            v, i = self.expr(t, i + 1)
            if i >= len(t) or t[i] != ("O", ")"):
                raise BasicError("SYNTAX ERROR")
            return v, i + 1
        if kind == "K" and val == "FN":
            name = t[i + 1][1]
            a, j = self.args(t, i + 2)
            if name not in self.fns:
                raise BasicError("UNDEFINED FUNCTION")
            params, body = self.fns[name]
            saved = {p: self.vars.get(p) for p in params}
            for p, v in zip(params, a):
                self.vars[p] = v
            try:
                r, _ = self.expr(body)
            finally:
                for p, v in saved.items():
                    if v is None:
                        self.vars.pop(p, None)
                    else:
                        self.vars[p] = v
            return r, j
        if kind == "K" and val in FUNCS:
            a, j = self.args(t, i + 1)
            return self.call(val, a), j
        if kind == "W":
            if i + 1 < len(t) and t[i + 1] == ("O", "("):
                a, j = self.args(t, i + 1)
                return self.array_get(val, a), j
            return self.vars.get(val, "" if val.endswith("$") else 0.0), i + 1
        raise BasicError("SYNTAX ERROR")

    def call(self, f, a):
        def num(k=0):
            if len(a) <= k or isinstance(a[k], str):
                raise BasicError("TYPE MISMATCH" if len(a) > k else "SYNTAX ERROR")
            return a[k]
        def s(k=0):
            if len(a) <= k or not isinstance(a[k], str):
                raise BasicError("TYPE MISMATCH" if len(a) > k else "SYNTAX ERROR")
            return a[k]
        try:
            if f == "ABS": return abs(num())
            if f == "INT": return float(math.floor(num()))
            if f == "FIX": return float(int(num()))
            if f == "SQR": return math.sqrt(num())
            if f == "SIN": return math.sin(num())
            if f == "COS": return math.cos(num())
            if f == "TAN": return math.tan(num())
            if f == "ATN": return math.atan(num())
            if f == "EXP": return math.exp(num())
            if f == "LOG": return math.log(num())
            if f == "SGN": return float((num() > 0) - (num() < 0))
            if f == "PI": return math.pi
            if f == "RND":
                n = a[0] if a else 1
                if not isinstance(n, str) and n > 1:     # CoCo style RND(6) = 1..6
                    return float(random.randint(1, int(n)))
                return random.random()
            if f == "LEN": return float(len(s()))
            if f == "LEFT$": return s()[:max(0, int(num(1)))]
            if f == "RIGHT$":
                n = max(0, int(num(1)))
                return s()[-n:] if n else ""
            if f == "MID$":
                st = max(1, int(num(1))) - 1
                return s()[st:] if len(a) < 3 else s()[st:st + max(0, int(num(2)))]
            if f == "CHR$": return chr(int(num()) % 256)
            if f == "ASC":
                if not s(): raise BasicError("ILLEGAL FUNCTION CALL")
                return float(ord(s()[0]))
            if f == "STR$": return fmt_num(num()).rstrip()
            if f == "VAL":
                m = re.match(r"\s*[-+]?(\d*\.\d+|\d+)(E[-+]?\d+)?", s(), re.I)
                return float(m.group(0)) if m else 0.0
            if f == "INSTR":
                if isinstance(a[0], str):
                    return float(a[0].find(a[1]) + 1)
                return float(s(1).find(s(2), int(num()) - 1) + 1)
            if f == "PEEK":
                addr = int(num())
                if addr in (-16384, 49152):                  # Apple keyboard: 128 + key if one is waiting
                    k = self.io.keys[0] if self.io.keys else ""
                    return float(128 + ord(k[0])) if k else 0.0
                return float(self.memory[addr % 65536])
            if f == "INKEY$": return self.io.keys.pop(0) if self.io.keys else ""
            if f == "POS": return float(self.column)
            if f == "UCASE$": return s().upper()
            if f == "LCASE$": return s().lower()
            if f == "STRING$":
                ch = a[1] if isinstance(a[1], str) else chr(int(a[1]))
                return (ch[:1] or " ") * int(num())
            if f == "SPACE$": return " " * int(num())
            if f == "TIMER": return float(int(time.time() % 86400))
            if f == "FRE": return 38911.0
        except BasicError:
            raise
        except (ValueError, OverflowError, IndexError):
            raise BasicError("ILLEGAL FUNCTION CALL")
        raise BasicError("SYNTAX ERROR")

    # ---------------------------------------------------------- arrays --
    def array_ref(self, name, idx, create=True):
        if name not in self.arrays:
            if not create:
                return None
            self.dim(name, [10] * len(idx))
        dims, data = self.arrays[name]
        if len(idx) != len(dims):
            raise BasicError("BAD SUBSCRIPT")
        flat = 0
        for k, d in zip(idx, dims):
            k = int(k)
            if k < 0 or k > d:
                raise BasicError("BAD SUBSCRIPT")
            flat = flat * (d + 1) + k
        return data, flat

    def dim(self, name, dims):
        size = 1
        for d in dims:
            size *= int(d) + 1
        self.arrays[name] = ([int(d) for d in dims], ["" if name.endswith("$") else 0.0] * size)

    def array_get(self, name, idx):
        data, k = self.array_ref(name, idx)
        return data[k]

    def assign(self, target, value):
        """target = ('W', name) or ('A', name, [index values])."""
        name = target[1]
        if name.endswith("$") != isinstance(value, str):
            raise BasicError("TYPE MISMATCH")
        if name.endswith("%"):
            value = float(int(value))
        if target[0] == "A":
            data, k = self.array_ref(name, target[2])
            data[k] = value
        else:
            self.vars[name] = value

    def target(self, t, i):
        if i >= len(t) or t[i][0] != "W":
            raise BasicError("SYNTAX ERROR")
        name = t[i][1]
        if i + 1 < len(t) and t[i + 1] == ("O", "("):
            a, j = self.args(t, i + 1)
            return ("A", name, a), j
        return ("W", name), i + 1

    # ----------------------------------------------------------- output --
    def out(self, text):
        self.io.write(text)
        for ch in text:
            self.column = 0 if ch == "\n" else self.column + 1

    # --------------------------------------------------------- running --
    def start(self, line=None):
        self.compile()
        self.reset_runtime()
        if not self.lines:
            return False
        if line is None:
            self.pc = (0, 0)
        else:
            self.pc = (self.find(line), 0)
        self.running = True
        return True

    def reset_runtime(self):
        data = self.data
        self.reset_vars()
        self.data = data
        self.column = getattr(self.io, "column", 0)

    def find(self, n):
        n = int(n)
        if n not in self.index:
            raise BasicError("UNDEFINED LINE %d" % n)
        return self.index[n]

    def run_immediate(self, text):
        """A line typed with no number, like PRINT 2+2. Returns True if a program started."""
        stmts = self.split_statements(tokenize(text))
        if not hasattr(self, "lines"):
            self.compile()
        self.imm = stmts
        self.pc = ("IMM", 0)
        self.running = True
        return True

    def step(self, budget=2000):
        """Run up to `budget` statements. Returns 'done', 'input', or 'more'."""
        while self.running and budget > 0:
            budget -= 1
            li, si = self.pc
            if li == "IMM":
                stmts, number = self.imm, None
            else:
                if li >= len(self.lines):
                    self.running = False
                    break
                number, stmts = self.lines[li]
            if si >= len(stmts):
                if li == "IMM":
                    self.running = False
                    break
                self.pc = (li + 1, 0)
                continue
            kind, toks = stmts[si]
            self.pc = (li, si + 1)
            try:
                r = self.execute(kind, toks)
            except BasicError as e:
                self.running = False
                if self.column:
                    self.out("\n")
                where = "" if number is None else " IN %d" % number
                self.out("?%s%s\n" % (e, where))
                return "done"
            except RecursionError:
                self.running = False
                self.out("?OUT OF MEMORY\n")
                return "done"
            except Exception as e:                    # never let a bug close the window
                self.running = False
                if self.column:
                    self.out("\n")
                self.out("?OMNIBASIC GOT CONFUSED%s: %s\n" % ("" if number is None else " IN %d" % number, e))
                if hasattr(self.io, "log_error"):
                    self.io.log_error()
                return "done"
            if r in ("input", "sleep"):
                return r
        return "more" if self.running else "done"

    def jump(self, n):
        self.pc = (self.find(n), 0)

    def execute(self, kind, t):
        if kind in ("REM", "DATA"):
            return
        if kind == "PRINT":
            return self.do_print(t)
        if kind == "LET":
            tg, i = self.target(t, 0)
            if i >= len(t) or t[i] != ("O", "="):
                raise BasicError("SYNTAX ERROR")
            v, i = self.expr(t, i + 1)
            self.assign(tg, v)
            return
        if kind == "GOTO":
            v, _ = self.expr(t)
            return self.jump(v)
        if kind == "GOSUB":
            v, _ = self.expr(t)
            self.gosub_stack.append(self.pc)
            return self.jump(v)
        if kind == "RETURN":
            if not self.gosub_stack:
                raise BasicError("RETURN WITHOUT GOSUB")
            self.pc = self.gosub_stack.pop()
            return
        if kind == "IF":
            cond, skip = t
            v, _ = self.expr(cond)
            if (v == "" if isinstance(v, str) else v == 0):
                li, si = self.pc
                if skip and si + skip - 1 < len(self.stmts_at(li)) and \
                        self.stmts_at(li)[si + skip - 1][0] == "ENDLINE":
                    self.pc = (li, si + skip)          # jump to the ELSE part
                else:
                    self.pc = (li, 10 ** 9)            # skip the rest of the line
            return
        if kind == "ENDLINE":
            li, _ = self.pc
            self.pc = (li, 10 ** 9)
            return
        if kind == "FOR":
            tg, i = self.target(t, 0)
            if t[i] != ("O", "="):
                raise BasicError("SYNTAX ERROR")
            start, i = self.expr(t, i + 1)
            if i >= len(t) or t[i] != ("K", "TO"):
                raise BasicError("SYNTAX ERROR")
            end, i = self.expr(t, i + 1)
            step = 1.0
            if i < len(t) and t[i] == ("K", "STEP"):
                step, i = self.expr(t, i + 1)
            self.assign(tg, start)
            self.for_stack = [f for f in self.for_stack if f[0] != tg[1]]
            self.for_stack.append((tg[1], end, step, self.pc))
            if (step >= 0 and start > end) or (step < 0 and start < end):
                self.skip_to_next(tg[1])
            return
        if kind == "NEXT":
            names = [x[1] for x in t if x[0] == "W"] or [None]
            for name in names:
                while self.for_stack and name and self.for_stack[-1][0] != name:
                    self.for_stack.pop()
                if not self.for_stack:
                    raise BasicError("NEXT WITHOUT FOR")
                var, end, step, back = self.for_stack[-1]
                v = self.vars.get(var, 0.0) + step
                self.vars[var] = v
                if (step >= 0 and v <= end) or (step < 0 and v >= end):
                    self.pc = back
                    return
                self.for_stack.pop()
            return
        if kind == "WHILE":
            v, _ = self.expr(t)
            if v == 0:
                self.skip_block("WHILE", "WEND")
            else:
                self.for_stack.append(("WHILE", t, None, (self.pc[0], self.pc[1] - 1)))
            return
        if kind == "WEND":
            for k in range(len(self.for_stack) - 1, -1, -1):
                if self.for_stack[k][0] == "WHILE":
                    back = self.for_stack[k][3]
                    del self.for_stack[k:]
                    self.pc = back
                    return
            raise BasicError("WEND WITHOUT WHILE")
        if kind in ("END", "STOP"):
            self.running = False
            if kind == "STOP":
                n = self.lines[self.pc[0]][0] if self.pc[0] != "IMM" else 0
                self.out("BREAK IN %d\n" % n)
            return
        if kind == "INPUT":
            return self.do_input(t)
        if kind == "DIM":
            self.do_dim(t)
            return
        if kind == "READ":
            i = 0
            while i < len(t):
                tg, i = self.target(t, i)
                if self.data_ptr >= len(self.data):
                    raise BasicError("OUT OF DATA")
                raw = self.data[self.data_ptr]
                self.data_ptr += 1
                if tg[1].endswith("$"):
                    self.assign(tg, raw)
                else:
                    try:
                        self.assign(tg, float(raw))
                    except ValueError:
                        raise BasicError("SYNTAX ERROR")
                if i < len(t) and t[i] == ("O", ","):
                    i += 1
            return
        if kind == "RESTORE":
            self.data_ptr = 0
            return
        if kind == "ON":
            v, i = self.expr(t)
            if i >= len(t) or t[i] not in (("K", "GOTO"), ("K", "GOSUB")):
                raise BasicError("SYNTAX ERROR")
            how = t[i][1]
            targets = [x[1] for x in t[i + 1:] if x[0] == "N"]
            k = int(v)
            if 1 <= k <= len(targets):
                if how == "GOSUB":
                    self.gosub_stack.append(self.pc)
                self.jump(targets[k - 1])
            return
        if kind in ("CLS", "HOME"):
            self.io.clear()
            self.column = 0
            return
        if kind == "CLEAR":
            keep = (self.data, self.pc)
            self.reset_vars()
            self.data, self.pc = keep
            return
        if kind == "DEF":
            if not t or t[0] != ("K", "FN"):
                raise BasicError("SYNTAX ERROR")
            name = t[1][1]
            params, i = [], 2
            if i < len(t) and t[i] == ("O", "("):
                i += 1
                while t[i] != ("O", ")"):
                    if t[i][0] == "W":
                        params.append(t[i][1])
                    i += 1
                i += 1
            if t[i] != ("O", "="):
                raise BasicError("SYNTAX ERROR")
            self.fns[name] = (params, t[i + 1:])
            return
        if kind == "RANDOMIZE":
            random.seed(self.expr(t)[0] if t else None)
            return
        if kind == "POKE":
            a, i = self.expr(t)
            v, _ = self.expr(t, i + 1)
            if int(a) in (-16368, 49168) and self.io.keys:   # Apple: clear the key just read
                self.io.keys.pop(0)
            self.memory[int(a) % 65536] = int(v) % 256
            return
        if kind in GFX_STATEMENTS:
            return self.do_gfx(kind, t)
        if kind == "HTAB":
            n = int(self.expr(t)[0])
            if n - 1 > self.column:
                self.out(" " * (n - 1 - self.column))
            return
        if kind in ("VTAB", "SPEED", "POP"):
            return
        if kind in ("INVERSE", "FLASH", "NORMAL"):
            if hasattr(self.io, "set_inverse"):
                self.io.set_inverse(kind != "NORMAL")
            return
        if kind == "BEEP":
            if t and self.dialect == "spectrum":           # BEEP duration, pitch
                d, i = self.expr(t)
                p, _ = self.expr(t, i + 1)
                return self.tones([(int(261.63 * 2 ** (p / 12.0)), int(d * 1000))])
            self.io.bell()
            return
        if kind == "GET":
            tg, _ = self.target(t, 0)
            k = self.io.keys.pop(0) if self.io.keys else ""
            self.assign(tg, k if tg[1].endswith("$") else float(ord(k)) if k else 0.0)
            return
        if kind in ("SLEEP", "PAUSE"):
            v = self.expr(t)[0] if t else 1
            secs = v / 50 if kind == "PAUSE" else v      # Spectrum PAUSE counts in 50ths
            self.io.sleep_until = time.time() + max(0, min(secs, 60))
            return "sleep"
        if kind == "SWAP":
            a, i = self.target(t, 0)
            b, _ = self.target(t, i + 1)
            va = self.array_get(a[1], a[2]) if a[0] == "A" else self.vars.get(a[1], 0.0)
            vb = self.array_get(b[1], b[2]) if b[0] == "A" else self.vars.get(b[1], 0.0)
            self.assign(a, vb)
            self.assign(b, va)
            return
        if kind == "CALL" and t and t[0] == ("O", "-") and len(t) > 1 and t[1] == ("N", 936.0):
            self.io.clear()                                  # Apple: CALL -936 clears the screen
            self.column = 0
            return
        if kind == "CALL" and t and t[0] == ("K", "CLEAR"):   # TI BASIC: CALL CLEAR
            self.io.clear()
            self.column = 0
            return
        if kind == "CALL" and t and t[0] == ("W", "SOUND"):   # TI: CALL SOUND(ms, freq, vol)
            a, _ = self.args(t, 1)
            if len(a) >= 2:
                return self.tones([(int(a[1]), int(abs(a[0])))])
            return
        if kind in ("CALL",):
            return                                 # accepted, no effect yet
        if kind in ("RUN", "LIST", "NEW", "SAVE", "LOAD", "CONT", "SYSTEM", "BYE", "QUIT",
                    "CATALOG", "DIR", "FILES", "HELP"):
            raise BasicError("CAN'T DO THAT INSIDE A PROGRAM")
        raise BasicError("SYNTAX ERROR")

    # ---------------------------------------------------------- graphics --
    def tones(self, notes):
        ms = self.io.tones(notes) if hasattr(self.io, "tones") else 0
        if ms:
            self.io.sleep_until = time.time() + ms / 1000.0
            return "sleep"

    def gshow(self):
        g = self.io.gfx
        if not g.visible:
            g.visible = True
            self.io.show_graphics(True)
        return g

    def point(self, t, i):
        """(x, y) -> ([x, y, ...], next index); a leading STEP or - is handled by callers."""
        a, i = self.args(t, i)
        if len(a) < 2:
            raise BasicError("SYNTAX ERROR")
        return a, i

    def rest_args(self, t, i):
        """Comma-separated extras after a point: numbers, or words like PSET, B, BF."""
        out = []
        while i < len(t) and t[i] == ("O", ","):
            i += 1
            if i < len(t) and t[i][0] in ("K", "W") and t[i][1] in ("PSET", "PRESET", "B", "BF"):
                out.append(t[i][1])
                i += 1
            elif i < len(t) and t[i] == ("O", ","):
                out.append(None)
            elif i < len(t):
                v, i = self.expr(t, i)
                out.append(v)
        return out, i

    def do_gfx(self, kind, t):
        g = self.io.gfx
        d = self.dialect
        if kind == "PMODE":
            return
        if kind == "SCREEN":
            a = []
            i = 0
            while i < len(t):
                v, i = self.expr(t, i)
                a.append(v)
                if i < len(t) and t[i] == ("O", ","):
                    i += 1
            mode = int(a[0]) if a else 0
            if mode == 0:
                g.visible = False
                self.io.show_graphics(False)
                return
            if d == "pc":
                g.set_mode(640 if mode == 2 else 320, 200)
            elif (g.w, g.h) != (256, 192) or g.flip:
                g.set_mode(256, 192)
            self.gshow()
            return
        if kind == "PCLS":
            g.clear(self.expr(t)[0] if t else None)
            self.gshow()
            return
        if kind == "COLOR" and t and t[0] == ("O", "="):   # Apple lo-res: COLOR=13
            v, _ = self.expr(t, 1)
            g.fg = 16 + int(v) % 16
            return
        if kind == "COLOR":
            a, i = [], 0
            while i < len(t):
                if t[i] == ("O", ","):
                    a.append(None)
                    i += 1
                    continue
                v, i = self.expr(t, i)
                a.append(v)
                if i < len(t) and t[i] == ("O", ","):
                    i += 1
            if a and a[0] is not None:
                g.fg = int(a[0])
            if len(a) > 1 and a[1] is not None:
                g.bg = int(a[1])
            return
        if kind in ("PSET", "PRESET"):
            a, i = self.point(t, 0)
            col = g.bg if kind == "PRESET" else (a[2] if len(a) > 2 else None)
            extra, _ = self.rest_args(t, i)
            if extra and extra[0] is not None and kind == "PSET":
                col = extra[0]
            self.gshow().pset(a[0], a[1], col)
            self.last_point = (a[0], a[1])
            return
        if kind == "LINE":
            i = 0
            start = self.last_point
            if i < len(t) and t[i] == ("O", "("):
                a, i = self.point(t, i)
                start = (a[0], a[1])
            if i >= len(t) or t[i] != ("O", "-"):
                raise BasicError("SYNTAX ERROR")
            b, i = self.point(t, i + 1)
            extra, _ = self.rest_args(t, i)
            col, mode = None, ""
            for e in extra:
                if e == "PRESET":
                    col = g.bg
                elif e in ("B", "BF"):
                    mode = e
                elif isinstance(e, float):
                    col = e
            gg = self.gshow()
            if mode:
                gg.box(start[0], start[1], b[0], b[1], col, fill=(mode == "BF"))
            else:
                gg.line(start[0], start[1], b[0], b[1], col)
            self.last_point = (b[0], b[1])
            return
        if kind == "CIRCLE":
            if t and t[0] == ("O", "("):                     # CoCo / PC: CIRCLE (x,y),r,c,ratio
                a, i = self.point(t, 0)
                extra, _ = self.rest_args(t, i)
                r = extra[0] if extra else 10
                col = extra[1] if len(extra) > 1 and isinstance(extra[1], float) else None
                ratio = extra[2] if len(extra) > 2 and isinstance(extra[2], float) else 1.0
                self.gshow().circle(a[0], a[1], r, col, ratio)
            else:                                            # Spectrum: CIRCLE x,y,r
                vals, i = [], 0
                while i < len(t):
                    v, i = self.expr(t, i)
                    vals.append(v)
                    if i < len(t) and t[i] == ("O", ","):
                        i += 1
                if len(vals) < 3:
                    raise BasicError("SYNTAX ERROR")
                self.spectrum_mode()
                self.gshow().circle(vals[0], vals[1], vals[2])
            return
        if kind == "PAINT":
            a, i = self.point(t, 0)
            extra, _ = self.rest_args(t, i)
            col = extra[0] if extra and isinstance(extra[0], float) else None
            border = extra[1] if len(extra) > 1 and isinstance(extra[1], float) else None
            self.gshow().paint(a[0], a[1], col, border)
            return
        if kind == "DRAW":
            v, i = self.expr(t)
            if isinstance(v, str):
                self.gshow().draw(v)
            else:                                            # Spectrum: DRAW dx,dy
                dy, _ = self.expr(t, i + 1)
                self.spectrum_mode()
                x0, y0 = self.last_point
                self.gshow().line(x0, y0, x0 + v, y0 + dy)
                self.last_point = (x0 + v, y0 + dy)
            return
        if kind == "GR":                                     # Apple lo-res: 40 x 40 blocks
            g.set_mode(40, 40)
            g.fg = 16
            self.gshow()
            return
        if kind == "PLOT" and d == "apple":
            x, i = self.expr(t)
            y, _ = self.expr(t, i + 1)
            self.gshow().pset(x, y)
            return
        if kind in ("HLIN", "VLIN"):                         # HLIN x1,x2 AT y   VLIN y1,y2 AT x
            a, i = self.expr(t)
            b, i = self.expr(t, i + 1)
            if i >= len(t) or t[i] != ("K", "AT"):
                raise BasicError("SYNTAX ERROR")
            at, _ = self.expr(t, i + 1)
            gg = self.gshow()
            if kind == "HLIN":
                gg.line(a, at, b, at)
            else:
                gg.line(at, a, at, b)
            return
        if kind == "PLOT":
            x, i = self.expr(t)
            y, _ = self.expr(t, i + 1)
            self.spectrum_mode()
            self.gshow().pset(x, y)
            self.last_point = (x, y)
            return
        if kind in ("HGR", "HGR2"):
            g.set_mode(280, 192)
            g.fg = 15
            self.gshow()
            return
        if kind == "HCOLOR":
            v, _ = self.expr(t, 1 if t and t[0] == ("O", "=") else 0)
            g.fg = {0: 0, 1: 1, 2: 7, 3: 15, 4: 0, 5: 8, 6: 3, 7: 15}.get(int(v) % 8, 15)
            return
        if kind == "HPLOT":
            i = 0
            gg = self.gshow()
            if i < len(t) and t[i] == ("K", "TO"):
                x0, y0 = self.last_point
            else:
                x0, i = self.expr(t, i)
                y0, i = self.expr(t, i + 1)
                gg.pset(x0, y0)
            while i < len(t) and t[i] == ("K", "TO"):
                x1, i = self.expr(t, i + 1)
                y1, i = self.expr(t, i + 1)
                gg.line(x0, y0, x1, y1)
                x0, y0 = x1, y1
            self.last_point = (x0, y0)
            return
        if kind in ("SET", "RESET"):                         # TRS-80 Model I blocky graphics
            a, _ = self.point(t, 0)
            if (g.w, g.h) != (128, 48):
                g.set_mode(128, 48)
                g.fg = 15
            self.gshow().pset(a[0], a[1], 0 if kind == "RESET" else 15)
            return
        if kind == "TEXT":
            g.visible = False
            self.io.show_graphics(False)
            return
        if kind == "PLAY":
            v, _ = self.expr(t)
            if not isinstance(v, str):
                raise BasicError("TYPE MISMATCH")
            return self.tones(play_notes(v, self.play_state))
        if kind == "SOUND":
            a, i = self.expr(t)
            b, _ = self.expr(t, i + 1) if i < len(t) else (1, 0)
            if d == "pc":                                    # SOUND hertz, clock ticks
                return self.tones([(int(a), int(b * 1000 / 18.2))])
            return self.tones([(int(110 + a * 12), int(b * 1000 / 15))])   # CoCo SOUND tone, length

    def spectrum_mode(self):
        g = self.io.gfx
        if (g.w, g.h, g.flip) != (256, 176, True):
            g.set_mode(256, 176, flip=True, background=15)
            g.fg = 0

    def stmts_at(self, li):
        return self.imm if li == "IMM" else self.lines[li][1]

    def do_dim(self, t):
        i = 0
        while i < len(t):
            if t[i][0] != "W":
                raise BasicError("SYNTAX ERROR")
            name = t[i][1]
            a, i = self.args(t, i + 1)
            self.dim(name, a)
            if i < len(t) and t[i] == ("O", ","):
                i += 1

    def skip_to_next(self, var):
        """Loop runs zero times: jump past its NEXT."""
        li, si = self.pc
        depth = 0
        while True:
            stmts = self.stmts_at(li)
            while si < len(stmts):
                k, toks = stmts[si]
                si += 1
                if k == "FOR":
                    depth += 1
                elif k == "NEXT":
                    names = [x[1] for x in toks if x[0] == "W"]
                    if depth == 0 and (not names or var in names):
                        self.for_stack.pop()
                        self.pc = (li, si)
                        return
                    depth -= 1
            if li == "IMM" or li + 1 >= len(self.lines):
                raise BasicError("FOR WITHOUT NEXT")
            li, si = li + 1, 0

    def skip_block(self, start, end):
        li, si = self.pc
        depth = 0
        while True:
            stmts = self.stmts_at(li)
            while si < len(stmts):
                k = stmts[si][0]
                si += 1
                if k == start:
                    depth += 1
                elif k == end:
                    if depth == 0:
                        self.pc = (li, si)
                        return
                    depth -= 1
            if li == "IMM" or li + 1 >= len(self.lines):
                raise BasicError("%s WITHOUT %s" % (start, end))
            li, si = li + 1, 0

    def do_print(self, t):
        i, newline = 0, True
        while i < len(t):
            if t[i] == ("O", ";"):
                newline = False
                i += 1
                continue
            if t[i] == ("O", ","):
                self.out(" " * (10 - self.column % 10))
                newline = False
                i += 1
                continue
            if t[i] == ("K", "AT"):                    # Spectrum: PRINT AT row,col;
                _, i = self.expr(t, i + 1)
                _, i = self.expr(t, i + 1)
                continue
            if t[i] in (("K", "TAB"), ("K", "SPC")):
                a, i = self.args(t, i + 1)
                n = int(a[0]) if a else 0
                self.out(" " * max(0, n - self.column) if self._last_kw(t, i) == "TAB" else " " * max(0, n))
                newline = False
                continue
            if t[i] == ("O", "#"):
                raise BasicError("FILES NOT SUPPORTED")
            v, i = self.expr(t, i)
            if isinstance(v, str) and ("\x93" in v or "\x07" in v):
                if "\x93" in v:                   # Commodore: PRINT CHR$(147) clears the screen
                    self.io.clear()
                    self.column = 0
                if "\x07" in v:
                    self.io.bell()
                v = v.replace("\x93", "").replace("\x07", "")
            self.out(fmt_num(v) if not isinstance(v, str) else v)
            newline = True
        if newline:
            self.out("\n")

    def _last_kw(self, t, end):
        for k in range(end - 1, -1, -1):
            if t[k] in (("K", "TAB"), ("K", "SPC")):
                return t[k][1]
        return "SPC"

    def do_input(self, t):
        prompt, i = "? ", 0
        if i < len(t) and t[i][0] == "S":
            prompt = t[i][1]
            i += 1
            if i < len(t) and t[i] == ("O", ";"):
                prompt += "? "
                i += 1
            elif i < len(t) and t[i] == ("O", ","):
                i += 1
        targets = []
        while i < len(t):
            tg, i = self.target(t, i)
            targets.append(tg)
            if i < len(t) and t[i] == ("O", ","):
                i += 1
        if not targets:
            raise BasicError("SYNTAX ERROR")
        self.out(prompt)
        self.waiting = targets
        return "input"

    def give_input(self, line):
        """The typed answer to an INPUT."""
        self.column = 0
        parts = [p.strip() for p in split_data(line)] if len(self.waiting) > 1 else [line.strip()]
        if len(parts) < len(self.waiting):
            parts += [""] * (len(self.waiting) - len(parts))
        for tg, p in zip(self.waiting, parts):
            if tg[1].endswith("$"):
                self.assign(tg, p.strip('"'))
            else:
                try:
                    self.assign(tg, float(p) if p else 0.0)
                except ValueError:
                    self.out("?REDO FROM START\n")
                    li, si = self.pc
                    self.pc = (li, si - 1)
                    self.waiting = None
                    return
        self.waiting = None


def split_data(text):
    out, cur, q = [], "", False
    for ch in text:
        if ch == '"':
            q = not q
        elif ch == "," and not q:
            out.append(cur.strip())
            cur = ""
            continue
        cur += ch
    out.append(cur.strip())
    return [x[1:-1] if len(x) > 1 and x[0] == x[-1] == '"' else x for x in out]


# ---------------------------------------------------------------------------
#  Graphics and sound: CoCo Extended Color BASIC (PMODE, SCREEN, PSET, LINE,
#  CIRCLE, PAINT, DRAW, PLAY, SOUND), plus Apple HGR/HPLOT, Spectrum PLOT
#  and IBM PC SCREEN/PSET/LINE/CIRCLE.
# ---------------------------------------------------------------------------

PALETTE = {   # CoCo colours 0-8, then extras so the PC's 16 colours work too
    0: "#000000", 1: "#20d020", 2: "#f0f040", 3: "#2040e0", 4: "#e02020", 5: "#f0f0e0",
    6: "#30d0d0", 7: "#e040e0", 8: "#f08020", 9: "#808080", 10: "#80ff80", 11: "#80ffff",
    12: "#ff8080", 13: "#ff80ff", 14: "#ffff80", 15: "#ffffff",
}
APPLE_LORES = ["#000000", "#e31e60", "#604ebd", "#ff44fd", "#00a360", "#9c9c9c", "#14cffd", "#d0c3ff",
               "#607203", "#ff6a3c", "#9c9c9c", "#ffa0d0", "#14f53c", "#d0dd8d", "#72ffd0", "#ffffff"]
for _k, _c in enumerate(APPLE_LORES):
    PALETTE[16 + _k] = _c
NOTE_STEPS = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


class Graphics:
    """A simple pixel screen. Colours are palette numbers."""

    def __init__(self):
        self.set_mode(256, 192)

    def set_mode(self, w, h, flip=False, background=0):
        self.w, self.h, self.flip = w, h, flip
        self.pix = [background] * (w * h)
        self.fg, self.bg = 1, background
        self.dirty = True
        self.drawn = False                           # has anything been drawn yet?
        self.visible = False
        self.cx, self.cy = w // 2, h // 2           # DRAW's pen position
        self.scale = 4                               # DRAW's S command (4 = normal size)

    def ok(self, x, y):
        return 0 <= x < self.w and 0 <= y < self.h

    def _y(self, y):
        return self.h - 1 - y if self.flip else y

    def pset(self, x, y, c=None):
        x, y = int(round(x)), self._y(int(round(y)))
        if self.ok(x, y):
            self.pix[y * self.w + x] = self.fg if c is None else int(c)
            self.dirty = self.drawn = True

    def get(self, x, y):
        x, y = int(x), self._y(int(y))
        return self.pix[y * self.w + x] if self.ok(x, y) else None

    def clear(self, c=None):
        self.pix = [self.bg if c is None else int(c)] * (self.w * self.h)
        self.dirty = True

    def line(self, x0, y0, x1, y1, c=None):
        x0, y0, x1, y1 = int(round(x0)), int(round(y0)), int(round(x1)), int(round(y1))
        dx, dy = abs(x1 - x0), -abs(y1 - y0)
        sx, sy = (1 if x0 < x1 else -1), (1 if y0 < y1 else -1)
        err = dx + dy
        for _ in range(4000):
            self.pset(x0, y0, c)
            if x0 == x1 and y0 == y1:
                break
            e2 = 2 * err
            if e2 >= dy:
                err += dy
                x0 += sx
            if e2 <= dx:
                err += dx
                y0 += sy

    def box(self, x0, y0, x1, y1, c=None, fill=False):
        if fill:
            for y in range(int(min(y0, y1)), int(max(y0, y1)) + 1):
                self.line(x0, y, x1, y, c)
        else:
            self.line(x0, y0, x1, y0, c)
            self.line(x1, y0, x1, y1, c)
            self.line(x1, y1, x0, y1, c)
            self.line(x0, y1, x0, y0, c)

    def circle(self, xc, yc, r, c=None, ratio=1.0):
        import math
        steps = max(24, int(r * 6))
        last = None
        for k in range(steps + 1):
            a = 2 * math.pi * k / steps
            p = (xc + r * math.cos(a), yc + r * ratio * math.sin(a))
            if last:
                self.line(last[0], last[1], p[0], p[1], c)
            last = p

    def paint(self, x, y, c=None, border=None):
        c = self.fg if c is None else int(c)
        x, y = int(x), self._y(int(y))
        if not self.ok(x, y):
            return
        start = self.pix[y * self.w + x]
        border = c if border is None else int(border)
        if start == c or start == border:
            return
        stack, w = [(x, y)], self.w
        while stack:
            px, py = stack.pop()
            if not self.ok(px, py):
                continue
            i = py * w + px
            v = self.pix[i]
            if v == border or v == c or (border == c and v != start):
                continue
            self.pix[i] = c
            stack += [(px + 1, py), (px - 1, py), (px, py + 1), (px, py - 1)]
        self.dirty = self.drawn = True

    def draw(self, cmds):
        """The CoCo/PC DRAW mini-language: U D L R E F G H, M x,y, C, B, N, S."""
        s, i, n = cmds.upper().replace(" ", ""), 0, len(cmds)
        blank = noupdate = False
        while i < len(s):
            ch = s[i]
            i += 1
            if ch == ";":
                continue
            if ch == "B":
                blank = True
                continue
            if ch == "N":
                noupdate = True
                continue
            j = i
            while j < len(s) and (s[j].isdigit() or s[j] in "+-,."):
                j += 1
            arg = s[i:j]
            i = j
            step = self.scale / 4.0
            if ch in "UDLREFGH":
                d = (float(arg) if arg else 1) * step
                vx, vy = {"U": (0, -1), "D": (0, 1), "L": (-1, 0), "R": (1, 0),
                          "E": (1, -1), "F": (1, 1), "G": (-1, 1), "H": (-1, -1)}[ch]
                nx, ny = self.cx + vx * d, self.cy + vy * d
            elif ch == "M":
                parts = arg.split(",")
                if len(parts) != 2:
                    continue
                rel = parts[0][:1] in "+-"
                a, b = float(parts[0]), float(parts[1])
                nx, ny = (self.cx + a * step, self.cy + b * step) if rel else (a, b)
            elif ch == "C":
                self.fg = int(float(arg or 0))
                continue
            elif ch == "S":
                self.scale = int(float(arg or 4)) or 4
                continue
            else:
                continue
            if not blank:
                self.line(self.cx, self.cy, nx, ny)
            if not noupdate:
                self.cx, self.cy = nx, ny
            blank = noupdate = False


def play_notes(text, state):
    """The PLAY mini-language: notes A-G (# + -), O octave, L length, T tempo,
    P pause, numbers 1-12 as notes. Returns [(frequency or 0, milliseconds)]."""
    s, i, out = text.upper().replace(" ", ""), 0, []
    while i < len(s):
        ch = s[i]
        i += 1
        j = i
        while j < len(s) and s[j].isdigit():
            j += 1
        num = int(s[i:j]) if j > i else None
        if ch in NOTE_STEPS or ch.isdigit():
            if ch.isdigit():
                j = i - 1
                while j < len(s) and s[j].isdigit():
                    j += 1
                semis = int(s[i - 1:j]) - 1
                i = j
            else:
                semis = NOTE_STEPS[ch]
                if i < len(s) and s[i] in "#+":
                    semis += 1
                    i += 1
                elif i < len(s) and s[i] == "-":
                    semis -= 1
                    i += 1
                j = i
                while j < len(s) and s[j].isdigit():
                    j += 1
                if j > i:
                    state["L"] = int(s[i:j]) or 4
                    i = j
            dots = 0
            while i < len(s) and s[i] == ".":
                dots += 1
                i += 1
            freq = 261.63 * 2 ** ((semis + 12 * (state["O"] - 2)) / 12.0)
            ms = (1000.0 / state["T"]) * 4 / state["L"]
            ms *= 1.5 ** dots
            out.append((int(freq), int(ms)))
            continue
        i = j
        if ch == "O" and num is not None:
            state["O"] = max(1, min(5, num))
        elif ch == "L" and num:
            state["L"] = num
        elif ch == "T" and num:
            state["T"] = num
        elif ch == "P":
            out.append((0, int((1000.0 / state["T"]) * 4 / (num or 4))))
        elif ch == "V":
            pass
    return out


# ---------------------------------------------------------------------------
#  TRANSLATE: rewrite a program in another computer's dialect.
#  Converts what has a direct equivalent; adds a note for what doesn't.
# ---------------------------------------------------------------------------
import re

TARGETS = {   # what you can type after TRANSLATE -> (machine name, dialect)
    "COCO": ("TRS-80 Color Computer", "coco"), "TRS80": ("TRS-80 Model I", "model1"),
    "MODEL1": ("TRS-80 Model I", "model1"), "C64": ("Commodore 64", "c64"),
    "COMMODORE": ("Commodore 64", "c64"), "APPLE": ("Apple II", "apple"),
    "SPECTRUM": ("Sinclair ZX Spectrum", "spectrum"), "SINCLAIR": ("Sinclair ZX Spectrum", "spectrum"),
    "ZX": ("Sinclair ZX Spectrum", "spectrum"), "TI": ("TI-99/4A", "ti"), "TI99": ("TI-99/4A", "ti"),
    "PC": ("IBM PC (GW-BASIC)", "pc"), "IBM": ("IBM PC (GW-BASIC)", "pc"), "GW": ("IBM PC (GW-BASIC)", "pc"),
}
DIALECT_OF_MACHINE = {name: d for name, d in TARGETS.values()}

CLEAR_SCREEN = {"coco": "CLS", "model1": "CLS", "c64": 'PRINT CHR$(147);', "apple": "HOME",
                "spectrum": "CLS", "ti": "CALL CLEAR", "pc": "CLS"}
BEEP = {"coco": "SOUND 200,2", "model1": None, "c64": None, "apple": "PRINT CHR$(7);",
        "spectrum": "BEEP .2,0", "ti": "CALL SOUND(200,440,2)", "pc": "BEEP"}
HAS_ELSE = {"coco", "model1", "pc"}
HAS_WHILE = {"pc"}
HAS_COLON = {"coco", "model1", "c64", "apple", "spectrum", "pc"}       # TI BASIC: one statement per line
HAS_LEFT = {"coco", "model1", "c64", "apple", "ti", "pc"}              # Spectrum slices strings instead
COCO_GRAPHICS = {"coco", "pc"}


def split_strings(line):
    """['code', '"string"', 'code', ...] so changes never touch text in quotes."""
    return re.split(r'("[^"]*"?)', line)


def code_sub(line, pattern, repl):
    parts = split_strings(line)
    for k in range(0, len(parts), 2):
        parts[k] = re.sub(pattern, repl, parts[k], flags=re.I)
    return "".join(parts)


def code_has(line, pattern):
    return any(re.search(pattern, p, re.I) for p in split_strings(line)[0::2])


def translate(program, target):
    """program: {line: text}. Returns (new_program, [notes])."""
    out, notes = {}, []
    beep = BEEP[target]
    for n in sorted(program):
        s = program[n]
        if re.match(r"\s*(REM|')", s, re.I):
            out[n] = s
            continue
        s = code_sub(s, r"\?\s*", "PRINT ")                                  # ? -> PRINT
        # clear the screen
        s = code_sub(s, r'PRINT\s*CHR\$\(\s*147\s*\)\s*;?', "\x01")
        s = code_sub(s, r"\bCALL\s+CLEAR\b|\bCLS\b|\bHOME\b", "\x01")
        s = s.replace("\x01", CLEAR_SCREEN[target])
        # random numbers: CoCo/Model I RND(N) vs INT(RND(1)*N)+1
        if target in ("coco", "model1"):
            s = code_sub(s, r"INT\s*\(\s*RND\s*(?:\(\s*1\s*\))?\s*\*\s*(\w+)\s*\)\s*\+\s*1", r"RND(\1)")
        else:
            rnd1 = "RND(1)" if target in ("c64", "apple") else "RND"
            s = code_sub(s, r"\bRND\s*\(\s*(?!1\s*\))(\w+)\s*\)", r"INT(%s*\1)+1" % rnd1)
            if target in ("pc", "spectrum", "ti"):
                s = code_sub(s, r"\bRND\s*\(\s*1\s*\)", "RND")
        # reading one key
        if target in ("c64", "apple"):
            s = code_sub(s, r"\b([A-Z]\w*\$)\s*=\s*INKEY\$", r"GET \1")
        else:
            s = code_sub(s, r"\bGET\s+([A-Z]\w*\$)", r"\1=INKEY$")
        if target == "ti" and code_has(s, r"INKEY\$|\bGET\b"):
            notes.append("%d: TI BASIC READS KEYS WITH CALL KEY(0,K,S)" % n)
        # beeps
        if code_has(s, r"\bBEEP\b(?!\s*[\d.])|\bSOUND\s+\d|CALL\s+SOUND|CHR\$\(\s*7\s*\)"):
            if beep:
                s = code_sub(s, r'\bBEEP\b(?!\s*[\d.])|\bSOUND\s+[\d.]+\s*,\s*[\d.]+|CALL\s+SOUND\s*\([^)]*\)|PRINT\s*CHR\$\(\s*7\s*\)\s*;?', beep)
            else:
                notes.append("%d: NO SIMPLE BEEP ON THIS COMPUTER" % n)
        # waiting
        m = re.search(r"\bSLEEP\s+([\d.]+)|\bPAUSE\s+([\d.]+)", s, re.I)
        if m:
            secs = float(m.group(1)) if m.group(1) else float(m.group(2)) / 50
            if target == "pc":
                wait = "SLEEP %g" % secs
            elif target == "spectrum":
                wait = "PAUSE %d" % int(secs * 50)
            else:
                wait = "FOR ZZ=1 TO %d:NEXT ZZ" % int(secs * 500)
            s = s[:m.start()] + wait + s[m.end():]
        # things some computers simply don't have
        if target not in HAS_WHILE and code_has(s, r"\bWHILE\b|\bWEND\b"):
            notes.append("%d: WHILE/WEND ONLY WORKS ON THE IBM PC - USE IF/GOTO" % n)
        if target not in HAS_ELSE and code_has(s, r"\bELSE\b"):
            notes.append("%d: NO ELSE HERE - SPLIT INTO TWO IF LINES" % n)
        if target not in HAS_COLON and code_has(s, r":"):
            notes.append("%d: TI BASIC NEEDS ONE STATEMENT PER LINE" % n)
        if target not in HAS_LEFT and code_has(s, r"\b(LEFT|RIGHT|MID)\$"):
            notes.append("%d: SPECTRUM SLICES STRINGS, E.G. A$(1 TO 3)" % n)
        if target not in COCO_GRAPHICS and target != "apple" and code_has(s, r"\b(PMODE|PCLS|PAINT|CIRCLE|DRAW|PLAY)\b|\bLINE\s*\("):
            notes.append("%d: COCO/PC GRAPHICS OR MUSIC - NOT ON THIS COMPUTER" % n)
        if target in ("model1", "c64", "ti", "spectrum") and code_has(s, r"\b(HGR|HPLOT|HCOLOR)\b"):
            notes.append("%d: APPLE HI-RES GRAPHICS - NOT ON THIS COMPUTER" % n)
        # whole-screen graphics on/off
        if target == "apple":
            s = code_sub(s, r"\bPMODE\s*[\d,\s]*:?\s*", "")
            s = code_sub(s, r"\bSCREEN\s*1\s*(,\s*\d+)?|\bPCLS\b\s*\d*", "HGR")
            s = code_sub(s, r"\bHGR\s*:\s*HGR\b", "HGR")
            s = code_sub(s, r"\bLINE\s*\(\s*([^,]+?)\s*,\s*([^)]+?)\s*\)\s*-\s*\(\s*([^,]+?)\s*,\s*([^)]+?)\s*\)(?![^:]*,\s*BF?\b)\s*(,\s*PSET)?",
                         r"HPLOT \1,\2 TO \3,\4")
            s = code_sub(s, r"\bCIRCLE\s*\(\s*([^,]+?)\s*,\s*([^)]+?)\s*\)\s*,\s*([\w.]+)[^:]*",
                         r"FOR ZT=0 TO 6.3 STEP .05:HPLOT \1+\3*COS(ZT),\2+\3*SIN(ZT):NEXT ZT")
        if target in COCO_GRAPHICS:
            hgr = "PMODE 4,1:PCLS:SCREEN 1,1" if target == "coco" else "SCREEN 1"
            s = code_sub(s, r"\bHGR2?\b", hgr)
            s = code_sub(s, r"\bHPLOT\s+([^,:]+?)\s*,\s*([^:T]+?)\s+TO\s+([^,:]+?)\s*,\s*([^:T]+?)\s*(?=:|$)",
                         r"LINE (\1,\2)-(\3,\4),PSET")
            s = code_sub(s, r"\bTEXT\b", "SCREEN 0" if target == "pc" else "SCREEN 0,0")
        if target != "apple" and code_has(s, r"\b(GR|HLIN|VLIN|INVERSE|FLASH|HTAB|VTAB)\b|COLOR\s*="):
            notes.append("%d: APPLE-ONLY COMMAND (LO-RES, HTAB/VTAB OR INVERSE)" % n)
        if target == "apple" and code_has(s, r"\b(PAINT|DRAW|PLAY)\b|,\s*BF?\b"):
            notes.append("%d: APPLESOFT HAS NO PAINT, DRAW, PLAY OR FILLED BOXES" % n)
        # simple points: PSET <-> HPLOT <-> PLOT <-> SET
        if target in ("c64", "ti") and code_has(s, r"\b(PSET|HPLOT|PLOT|SET)\b"):
            notes.append("%d: NO GRAPHICS COMMANDS IN THIS COMPUTER'S BASIC" % n)
        if target == "model1":
            s = code_sub(s, r"\bPSET\s*\(\s*([^,]+?)\s*,\s*([^,)]+?)\s*(?:,[^)]*)?\)", r"SET(\1/2,\2/4)")
        if target == "apple":
            s = code_sub(s, r"\bPSET\s*\(\s*([^,]+?)\s*,\s*([^,)]+?)\s*(?:,[^)]*)?\)", r"HPLOT \1,\2")
        elif target in COCO_GRAPHICS:
            s = code_sub(s, r"\bHPLOT\s+([^,:]+?)\s*,\s*([^:T]+?)\s*(?=:|$)", r"PSET(\1,\2)")
        elif target == "spectrum":
            s = code_sub(s, r"\bPSET\s*\(\s*([^,]+?)\s*,\s*([^,)]+?)\s*(?:,[^)]*)?\)", r"PLOT \1,175-(\2)")
        out[n] = s.strip()
    return out, notes


# ---------------------------------------------------------------------------
#  Turning spoken words into BASIC:  "ten print hello world"
#                                ->  10 PRINT "HELLO WORLD"
# ---------------------------------------------------------------------------
import re

ONES = {"zero": 0, "oh": 0, "one": 1, "two": 2, "to": 2, "too": 2, "three": 3, "four": 4, "for": 4,
        "five": 5, "six": 6, "seven": 7, "eight": 8, "ate": 8, "nine": 9, "ten": 10, "eleven": 11,
        "twelve": 12, "thirteen": 13, "fourteen": 14, "fifteen": 15, "sixteen": 16, "seventeen": 17,
        "eighteen": 18, "nineteen": 19}
TENS = {"twenty": 20, "thirty": 30, "forty": 40, "fifty": 50, "sixty": 60, "seventy": 70,
        "eighty": 80, "ninety": 90}

PHRASES = [                      # longest first; spoken words -> BASIC
    ("clear screen", "CLS"), ("go to", "GOTO"), ("go sub", "GOSUB"), ("gosub", "GOSUB"),
    ("goto", "GOTO"), ("greater than or equal to", ">="), ("less than or equal to", "<="),
    ("not equal to", "<>"), ("greater than", ">"), ("less than", "<"), ("divided by", "/"),
    ("open paren", "("), ("close paren", ")"), ("open bracket", "("), ("close bracket", ")"),
    ("left paren", "("), ("right paren", ")"), ("left dollar", "LEFT$"), ("right dollar", "RIGHT$"),
    ("mid dollar", "MID$"), ("chr dollar", "CHR$"), ("inkey dollar", "INKEY$"),
    ("question mark", "?"), ("to the power of", "^"),
]
WORDS = {
    "equals": "=", "equal": "=", "plus": "+", "minus": "-", "times": "*", "multiplied": "*",
    "over": "/", "colon": ":", "semicolon": ";", "comma": ",", "dollar": "$", "string": "$",
    "print": "PRINT", "let": "LET", "input": "INPUT", "if": "IF", "then": "THEN", "else": "ELSE",
    "next": "NEXT", "step": "STEP", "end": "END", "stop": "STOP", "return": "RETURN", "rem": "REM",
    "remark": "REM", "dim": "DIM", "read": "READ", "data": "DATA", "restore": "RESTORE",
    "cls": "CLS", "home": "HOME", "and": "AND", "or": "OR", "not": "NOT", "rnd": "RND",
    "random": "RND", "int": "INT", "integer": "INT", "while": "WHILE", "wend": "WEND",
    "beep": "BEEP", "run": "RUN", "list": "LIST", "new": "NEW", "sleep": "SLEEP", "len": "LEN",
    "length": "LEN", "abs": "ABS", "sqr": "SQR", "chr": "CHR$", "get": "GET",
}
LETTERS = {"a": "A", "ay": "A", "be": "B", "bee": "B", "b": "B", "see": "C", "sea": "C", "c": "C",
           "dee": "D", "d": "D", "e": "E", "ef": "F", "f": "F", "gee": "G", "g": "G", "h": "H",
           "aitch": "H", "i": "I", "eye": "I", "jay": "J", "j": "J", "kay": "K", "k": "K", "el": "L",
           "l": "L", "em": "M", "m": "M", "en": "N", "n": "N", "o": "O", "pee": "P", "p": "P",
           "queue": "Q", "q": "Q", "are": "R", "r": "R", "ess": "S", "s": "S", "tea": "T", "tee": "T",
           "t": "T", "you": "U", "u": "U", "vee": "V", "v": "V", "w": "W", "ex": "X", "x": "X",
           "why": "Y", "y": "Y", "zed": "Z", "zee": "Z", "z": "Z"}
COMMANDS = {"RUN", "LIST", "NEW", "CLS", "HOME"}


def words_to_numbers(words):
    """Join number words: ['one', 'hundred', 'twenty'] -> ['120']."""
    out, i = [], 0
    while i < len(words):
        w = words[i]
        if w.isdigit() or w in ONES or w in TENS or (w == "hundred" and out and out[-1].isdigit()):
            total, cur, used = 0, None, 0
            j = i
            while j < len(words):
                x = words[j]
                if x.isdigit():
                    if cur is not None:
                        break
                    cur = int(x)
                elif x in TENS and (cur is None or cur % 100 == 0 and cur >= 100):
                    cur = (cur or 0) + TENS[x]
                elif x in ONES and (cur is None or (cur % 10 == 0 and cur % 100 != 0) or
                                    (cur >= 100 and cur % 100 == 0)):
                    if x in ("to", "too", "for", "oh", "ate"):
                        break                      # "to" / "for" are words, not numbers
                    cur = (cur or 0) + ONES[x]
                elif x == "and" and cur is not None and cur >= 100 and cur % 100 == 0 and \
                        j + 1 < len(words) and (words[j + 1] in ONES or words[j + 1] in TENS):
                    pass                           # "two hundred and fifty"
                elif x == "hundred" and cur is not None and cur < 100:
                    cur *= 100
                elif x == "thousand" and cur is not None:
                    total += cur * 1000
                    cur = 0
                else:
                    break
                j += 1
            if j == i:
                out.append(w)
                i += 1
                continue
            out.append(str(total + (cur or 0)))
            i = j
        else:
            out.append(w)
            i += 1
    return out


def speech_to_basic(text):
    """Returns (basic_line, submit_now)."""
    raw = text.strip()
    t = raw.lower()
    t = re.sub(r"[^a-z0-9$.\s\"'!?]", " ", t)
    t = re.sub(r"^\s*line\s+(?=[a-z0-9])", "", t)       # "line fifteen print..." -> 15 PRINT
    for spoken in ("close quotation marks", "close quotation mark", "close quotation", "close quote",
                   "end quotation", "end quote", "end of quote", "unquote"):
        t = re.sub(r"\b%s\b" % spoken, " \x03 ", t)
    for spoken in ("open quotation marks", "open quotation mark", "quotation marks", "quotation mark",
                   "open quotation", "open quote", "begin quote"):
        t = re.sub(r"\b%s\b" % spoken, " \x02 ", t)
    t = t.replace('"', " \x02 ", 1).replace('"', " \x03 ", 1) if t.count('"') >= 2 else t.replace('"', " ")
    for spoken, basic in PHRASES:
        t = re.sub(r"\b%s\b" % re.escape(spoken), " \x01%s " % basic, t)
    words = t.split()
    # "spell a a r o n" -> AARON  (for words that aren't in the word list)
    joined, k = [], 0
    while k < len(words):
        if words[k] == "spell":
            letters = []
            k += 1
            while k < len(words) and words[k] in LETTERS:
                letters.append(LETTERS[words[k]])
                k += 1
            if letters:
                joined.append("\x04" + "".join(letters))
            continue
        joined.append(words[k])
        k += 1
    words = joined
    out, i = [], 0
    words = words_to_numbers(words)
    expecting_text = False                       # right after PRINT, plain words become "TEXT"
    while i < len(words):
        w = words[i]
        if w.startswith("\x04"):                  # a spelled-out word
            if expecting_text:
                out.append('"%s"' % w[1:])
                expecting_text = False
            else:
                out.append(w[1:])
            i += 1
            continue
        if w.startswith("\x01"):
            out.append(w[1:])
            expecting_text = False
            i += 1
            continue
        if w in ("quote", "quotes", "quotation", "\x02"):
            j = i + 1
            buf = []
            while j < len(words) and words[j] not in ("unquote", "\x03", "quote", "quotation"):
                buf.append(words[j])
                j += 1
            out.append('"%s"' % " ".join(b.lstrip("\x04") for b in buf).upper())
            i = j + 1
            expecting_text = False
            continue
        if expecting_text and w not in WORDS and w not in LETTERS and not w.isdigit():
            buf = []
            while i < len(words) and words[i] not in ("semicolon", "colon", "comma") and \
                    not words[i].startswith("\x01"):
                buf.append(words[i])
                i += 1
            out.append('"%s"' % " ".join(b.lstrip("\x04") for b in buf).upper())
            expecting_text = False
            continue
        if w == "to" and out and out[-1] not in ("GOTO", "GOSUB"):
            out.append("TO")
        elif w == "for" and (not out or out[-1].isdigit() or out[-1] == ":"):
            out.append("FOR")
        elif w in WORDS:
            out.append(WORDS[w])
        elif w.isdigit() or re.fullmatch(r"\d+\.\d+", w):
            out.append(w)
        elif w in LETTERS:
            out.append(LETTERS[w])
        else:
            out.append(w.upper())
        expecting_text = out[-1] == "PRINT"
        i += 1
    # glue: "A $" -> "A$", "CHR$ (" stays spaced
    line = " ".join(out)
    line = re.sub(r"\b([A-Z]) \$", r"\1$", line)
    line = re.sub(r"\( ", "(", line)
    line = re.sub(r" \)", ")", line)
    line = line.replace(" ,", ",").replace(" ;", ";")
    submit = bool(line)
    return line, submit


COMMON_WORDS = """hello world hi there my name is what your how are you good bye goodbye yes no game over
win lose score again play welcome aaron harry basic computer happy fun cool number guess high low
correct wrong type the a an of in on it this me i am love great big small fast slow hot cold red blue
green yellow white black time day night morning friend friends one more try enter press any key ready
done start finish lucky loop count counting forever ok okay thanks thank please answer question age old
years name's let's go here now hey super nice awesome wicked pissah boston dog cat bird fish happy sad
mad rocks rules best ever total sum average result value guess guessed tries left out game's player""".split()

CONTROL_WORDS = """enter return scratch that clear line erase delete cancel start over stop break escape
spell quote quotes unquote quotation mark marks open close end begin paren parenthesis bracket left right mid
greater less than equal equals not divided by power of the question screen underscore space and do it
yes""".split()


def vocabulary():
    """Every word voice typing listens for. A fixed list makes Windows far more accurate."""
    words = set(ONES) | set(TENS) | {"hundred", "thousand"} | set(WORDS) | set(LETTERS)
    for spoken, _ in PHRASES:
        words |= set(spoken.split())
    words |= set(COMMON_WORDS) | set(CONTROL_WORDS)
    return sorted(w for w in words if w.isalpha() or "'" in w)


def build_srgs(lang="en-US", free_quotes=False):
    """A grammar that knows the SHAPE of a BASIC line ("ten print hello world",
    "twenty go to ten", "run"), so random noise and other voices can't fit it."""
    from xml.sax.saxutils import escape
    def one_of(words):
        return "<one-of>" + "".join("<item>%s</item>" % escape(w) for w in words) + "</one-of>"
    ones = ["one", "two", "three", "four", "five", "six", "seven", "eight", "nine"]
    teens = ["ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen",
             "eighteen", "nineteen"]
    tens = ["twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"]
    letters = sorted({v.lower() for v in LETTERS.values()})
    text_words = sorted(set(COMMON_WORDS) | set(ONES) | set(TENS) | {"hundred"})
    rules = {
        "ones": one_of(ones),
        "under100": '<one-of><item><ruleref uri="#ones"/></item><item>%s</item>'
                    '<item>%s<item repeat="0-1"><ruleref uri="#ones"/></item></item></one-of>'
                    % (one_of(teens), one_of(tens)),
        "num": '<one-of><item>zero</item><item><ruleref uri="#under100"/></item>'
               '<item><ruleref uri="#ones"/> hundred <item repeat="0-1">and</item>'
               '<item repeat="0-1"><ruleref uri="#under100"/></item></item>'
               '<item><ruleref uri="#ones"/> thousand <item repeat="0-1"><ruleref uri="#under100"/></item></item></one-of>',
        "letter": one_of(letters),
        "var": '<ruleref uri="#letter"/><item repeat="0-1">%s</item>' % one_of(["dollar", "string"]),
        "words": '<item repeat="1-10">%s</item>' % one_of(text_words + letters),
        "quoted": '<one-of><item>quote</item><item>open quote</item><item>quotation</item></one-of>'
                  + ('<one-of><item><ruleref uri="#words"/></item>'
                     '<item weight="0.2"><ruleref uri="grammar:dictation"/></item></one-of>' if free_quotes
                     else '<ruleref uri="#words"/>') +
                  '<one-of><item>unquote</item><item>close quote</item><item>end quote</item>'
                  '<item>close quotation</item></one-of>',
        "value": '<one-of><item><ruleref uri="#num"/></item><item><ruleref uri="#var"/></item>'
                 '<item><ruleref uri="#quoted"/></item><item>random</item></one-of>',
        "op": one_of(["plus", "minus", "times", "divided by", "equals", "greater than", "less than",
                      "not equal to", "and", "or"]),
        "expr": '<ruleref uri="#value"/><item repeat="0-3"><ruleref uri="#op"/><ruleref uri="#value"/></item>',
        "printstuff": '<one-of><item><ruleref uri="#quoted"/></item><item><ruleref uri="#expr"/></item>'
                      '<item><ruleref uri="#words"/></item></one-of>'
                      '<item repeat="0-2">%s<ruleref uri="#printstuff2"/></item>' % one_of(["semicolon", "comma"]),
        "printstuff2": '<one-of><item><ruleref uri="#quoted"/></item><item><ruleref uri="#expr"/></item></one-of>',
        "stmt": '<one-of>'
                '<item>print <item repeat="0-1"><ruleref uri="#printstuff"/></item></item>'
                '<item>go to <ruleref uri="#num"/></item>'
                '<item>go sub <ruleref uri="#num"/></item>'
                '<item>input <item repeat="0-1"><ruleref uri="#quoted"/> semicolon</item><ruleref uri="#var"/></item>'
                '<item><item repeat="0-1">let</item><ruleref uri="#var"/> equals <ruleref uri="#expr"/></item>'
                '<item>for <ruleref uri="#letter"/> equals <ruleref uri="#expr"/> to <ruleref uri="#expr"/>'
                '<item repeat="0-1">step <ruleref uri="#expr"/></item></item>'
                '<item>next <item repeat="0-1"><ruleref uri="#letter"/></item></item>'
                '<item>if <ruleref uri="#expr"/> then <one-of><item><ruleref uri="#num"/></item>'
                '<item>print <ruleref uri="#printstuff"/></item><item>go to <ruleref uri="#num"/></item></one-of></item>'
                ''
                '<item>dim <ruleref uri="#var"/> open paren <ruleref uri="#num"/> close paren</item>'
                '%s</one-of>' % "".join("<item>%s</item>" % w for w in
                    ["return", "end", "stop", "clear screen", "cls", "home", "beep", "restore"]),
        # Line numbers go up in tens (10, 20, 150...), so "ten" can't be mistaken for
        # "sixteen".  For an odd one, say "line fifteen".
        "linenum": '<one-of><item>ten</item><item>%s</item>'
                   '<item><ruleref uri="#ones"/> hundred <item repeat="0-1">and</item>'
                   '<item repeat="0-1"><one-of><item>ten</item><item>%s</item></one-of></item></item>'
                   '<item><ruleref uri="#ones"/> thousand <item repeat="0-1"><one-of><item>ten</item>'
                   '<item>%s</item></one-of></item></item>'
                   '</one-of>' % (one_of(tens), one_of(tens), one_of(tens)),
        "top": '<one-of>'
               '<item><item repeat="0-1"><ruleref uri="#linenum"/></item><ruleref uri="#stmt"/>'
               '<item repeat="0-1">enter</item></item>'
               '<item><ruleref uri="#linenum"/></item>'
               '<item weight="0.3"><ruleref uri="#quoted"/><item repeat="0-1">enter</item></item>'
               '%s</one-of>' % "".join('<item weight="3">%s</item>' % w for w in
                    ["run", "list", "new", "enter", "scratch that", "erase", "cancel", "start over",
                     "stop", "break", "dir"]),
    }
    body = "".join('<rule id="%s" scope="%s">%s</rule>' % (k, "public" if k == "top" else "private", v)
                   for k, v in rules.items())
    return ('<?xml version="1.0" encoding="UTF-8"?>'
            '<grammar version="1.0" xml:lang="%s" root="top" xmlns="http://www.w3.org/2001/06/grammar">'
            '%s</grammar>' % (lang, body))


# ---------------------------------------------------------------------------
#  The window: a retro screen for each machine, typing, and voice typing.
# ---------------------------------------------------------------------------
import os, queue, subprocess, sys, threading, time
import tkinter as tk
from tkinter import messagebox

HERE = os.path.dirname(os.path.abspath(__file__))
PROGRAM_DIR = os.path.join(HERE, "basic_programs")

MACHINES = {
    "TRS-80 Color Computer": dict(bg="#2fb52f", fg="#0b2a0b", border="#0b2a0b", cols=32, size=17,
        upper=True, prompt="OK", banner="EXTENDED COLOR BASIC MODE\nOMNI BASIC FOR THE COCO FAN\n"),
    "TRS-80 Model I": dict(bg="#101010", fg="#e8e8e8", border="#2a2a2a", cols=64, size=13,
        upper=True, prompt="READY\n>", banner="RADIO SHACK LEVEL II BASIC MODE\n"),
    "Commodore 64": dict(bg="#3e31a2", fg="#a5a0ff", border="#7c70da", cols=40, size=16,
        upper=True, prompt="READY.", banner="\n    **** COMMODORE 64 MODE ****\n\n 64K RAM SYSTEM  38911 BASIC BYTES FREE\n\n"),
    "Apple II": dict(bg="#050505", fg="#33ff33", border="#1a1a1a", cols=40, size=16,
        upper=True, prompt="]", banner="APPLE ][ MODE - APPLESOFT STYLE BASIC\n\n"),
    "Sinclair ZX Spectrum": dict(bg="#d7d7d7", fg="#000000", border="#d7d7d7", cols=32, size=17,
        upper=True, prompt="0 OK, 0:1", banner="SINCLAIR ZX SPECTRUM MODE\n(C) OMNI BASIC\n\n"),
    "TI-99/4A": dict(bg="#3fb8e0", fg="#000000", border="#3fb8e0", cols=28, size=18,
        upper=True, prompt=">", banner="TI BASIC MODE\nREADY\n"),
    "IBM PC (GW-BASIC)": dict(bg="#000000", fg="#c0c0c0", border="#000000", cols=80, size=12,
        upper=False, prompt="Ok", banner="GW-BASIC MODE  -  Omni BASIC\n60300 Bytes free\n"),
}

HELP_TEXT = """OMNI BASIC SPEAKS EVERY 80S DIALECT.
TYPE A LINE WITH A NUMBER TO ADD IT:
  10 PRINT "HELLO WORLD"
  20 GOTO 10
COMMANDS: RUN  LIST  NEW  CLS/HOME
  SAVE "NAME"  LOAD "NAME"  DIR
  BYE (QUIT)   HELP
ESC OR THE BREAK BUTTON STOPS A PROGRAM.
STATEMENTS: PRINT ? INPUT LET IF THEN
  ELSE GOTO GOSUB RETURN FOR NEXT STEP
  WHILE WEND DIM READ DATA RESTORE ON
  DEF FN END STOP REM ' CLS HOME GET
  POKE BEEP SLEEP PAUSE SWAP RANDOMIZE
FUNCTIONS: ABS INT SQR SIN COS TAN ATN
  EXP LOG RND SGN LEN LEFT$ RIGHT$ MID$
  CHR$ ASC STR$ VAL INSTR PEEK INKEY$
  STRING$ UCASE$ LCASE$ TIMER
VOICE TYPING: SAY "TEN PRINT HELLO
  WORLD", THEN "ENTER" TO PUT IT IN.
  PAUSES ARE FINE - IT KEEPS ADDING.
  "SCRATCH THAT" ERASES THE LINE.
  PUSH TO TALK: HOLD F2 WHILE SPEAKING.
  RESET UNSTICKS THINGS (KEEPS PROGRAM).
  SAY "QUOTE ... UNQUOTE" FOR A SENTENCE.
  A WORD IT DOESN'T KNOW? SPELL IT:
  "SPELL A A R O N".
  "RUN", "LIST", "CLEAR SCREEN" GO
  STRAIGHT IN. "STOP" BREAKS A PROGRAM.
TI USERS: CALL CLEAR WORKS TOO.
GRAPHICS (COCO): PMODE 4,1:PCLS:SCREEN 1,1
  PSET(X,Y,C) LINE(A,B)-(C,D),PSET,BF
  CIRCLE(X,Y),R  PAINT(X,Y),C,B
  DRAW "U10R10D10L10"  COLOR F,B
APPLE: HGR HCOLOR=3 HPLOT X,Y TO X,Y TEXT
  GR COLOR=13 PLOT X,Y HLIN A,B AT Y
  VLIN A,B AT X  HTAB  INVERSE  NORMAL
  CALL -936  PEEK(-16384) FOR KEYS
SPECTRUM: PLOT X,Y DRAW DX,DY CIRCLE X,Y,R
PC: SCREEN 1  PSET  LINE  CIRCLE
MODEL I: SET(X,Y) RESET(X,Y)
SOUND: PLAY "CDEFGAB"  SOUND 100,5  BEEP
A PICTURE STAYS UP TILL YOU PRESS A KEY.
TRANSLATE C64 (OR COCO TRS80 APPLE
  SPECTRUM TI PC) REWRITES YOUR PROGRAM
  FOR THAT COMPUTER AND LISTS ANYTHING
  IT CAN'T CONVERT.
"""

# ------------------------------------------------------------ listening --
DICTATE_SCRIPT = r"""
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
$parentId = [int]$env:OMNI_PARENT_PID
try {
    Add-Type -AssemblyName System.Speech
    $rec = New-Object System.Speech.Recognition.SpeechRecognitionEngine
    $rec.SetInputToDefaultAudioDevice()
    # Listen only for things shaped like BASIC lines ("ten print hello world",
    # "twenty go to ten", "run"), so other voices and noise can't sneak in.
    # First try the grammar that lets you say anything between quote and unquote;
    # if this PC can't do free dictation, use the strict one.
    $loaded = $false
    foreach ($pair in @(@($env:OMNI_GRAMMAR_FREE, "BASIC grammar loaded (free words in quotes)"),
                        @($env:OMNI_GRAMMAR, "BASIC-shaped grammar loaded"))) {
        if ($loaded -or -not $pair[0]) { continue }
        try {
            $culture = $rec.RecognizerInfo.Culture.Name
            $xml = [System.IO.File]::ReadAllText($pair[0])
            $xml = $xml -replace 'xml:lang="[^"]*"', ('xml:lang="' + $culture + '"')
            $fixed = $pair[0] + ".local.xml"
            [System.IO.File]::WriteAllText($fixed, $xml)
            $rec.LoadGrammar((New-Object System.Speech.Recognition.Grammar($fixed)))
            $loaded = $true
            [Console]::Out.WriteLine("INFO|" + $pair[1]); [Console]::Out.Flush()
        } catch {
            $m = $_.Exception.Message
            if ($_.Exception.InnerException) { $m = $_.Exception.InnerException.Message }
            [Console]::Out.WriteLine("INFO|grammar fallback: " + ($m -replace "[\r\n]+", " ")); [Console]::Out.Flush()
        }
    }
    if (-not $loaded) {
        $choices = New-Object System.Speech.Recognition.Choices
        foreach ($w in ($env:OMNI_WORDS -split "`n")) { if ($w.Trim()) { $choices.Add([string[]]@($w.Trim())) } }
        $one = New-Object System.Speech.Recognition.GrammarBuilder($choices)
        $many = New-Object System.Speech.Recognition.GrammarBuilder
        $many.Append($one, 1, 30)
        $rec.LoadGrammar((New-Object System.Speech.Recognition.Grammar($many)))
    }
    # Wait for you to finish: after "ten" it waits 1.5 seconds for the rest of the line.
    $rec.EndSilenceTimeout = [TimeSpan]::FromSeconds(0.8)
    $rec.EndSilenceTimeoutAmbiguous = [TimeSpan]::FromSeconds(1.5)
} catch {
    $m = $_.Exception.Message
    if ($_.Exception.InnerException) { $m = $_.Exception.InnerException.Message }
    [Console]::Out.WriteLine("ERR|" + ($m -replace "[\r\n]+", " ")); [Console]::Out.Flush(); exit 3
}
Register-ObjectEvent -InputObject $rec -EventName SpeechRecognized -SourceIdentifier "heard" | Out-Null
Register-ObjectEvent -InputObject $rec -EventName RecognizeCompleted -SourceIdentifier "stopped" | Out-Null
Register-ObjectEvent -InputObject $rec -EventName SpeechRecognitionRejected -SourceIdentifier "rejected" | Out-Null
$rec.RecognizeAsync([System.Speech.Recognition.RecognizeMode]::Multiple)
[Console]::Out.WriteLine("READY"); [Console]::Out.Flush()
while ($true) {
    if (-not (Get-Process -Id $parentId -ErrorAction SilentlyContinue)) { exit 0 }
    $e = Wait-Event -Timeout 1
    if ($e -eq $null) { continue }
    Remove-Event -EventIdentifier $e.EventIdentifier
    if ($e.SourceIdentifier -eq "heard") {
        $r = $e.SourceEventArgs.Result
        if ($r -ne $null -and $r.Confidence -ge 0.40) { [Console]::Out.WriteLine("HEARD|" + $r.Text); [Console]::Out.Flush() }
        elseif ($r -ne $null) { [Console]::Out.WriteLine("LOW|" + $r.Text); [Console]::Out.Flush() }
    } elseif ($e.SourceIdentifier -eq "rejected") {
        [Console]::Out.WriteLine("MISS|"); [Console]::Out.Flush()
    } elseif ($e.SourceIdentifier -eq "stopped") {
        Start-Sleep -Seconds 1
        try { $rec.SetInputToDefaultAudioDevice(); $rec.RecognizeAsync([System.Speech.Recognition.RecognizeMode]::Multiple) } catch {}
    }
}
"""


NUMBER_STARTS = {"ten", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety",
                 "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"}

VOICE_LOG = os.path.join(HERE, "omnibasic_voice_log.txt")
ERROR_LOG = os.path.join(HERE, "omnibasic_error_log.txt")


def clean_text(s):
    """Pasted text: plain quotes and dashes, no odd characters that could upset Windows."""
    swaps = {"\u201c": '"', "\u201d": '"', "\u201e": '"', "\u2018": "'", "\u2019": "'",
             "\u2013": "-", "\u2014": "-", "\u2212": "-", "\u00d7": "*", "\u00f7": "/",
             "\u2026": "...", "\u00a0": " ", "\t": " ", "\r": ""}
    for a, b in swaps.items():
        s = s.replace(a, b)
    return "".join(ch for ch in s if ch == "\n" or (32 <= ord(ch) < 127))


def write_error_log():
    """Save the details of a problem, so it can be fixed."""
    import traceback
    try:
        with open(ERROR_LOG, "a", encoding="utf-8") as f:
            f.write("\n" + time.strftime("%Y-%m-%d %H:%M:%S") + "\n" + traceback.format_exc())
    except Exception:
        pass


def log_voice(words):
    """Keep what voice typing heard, to help fix it."""
    try:
        with open(VOICE_LOG, "a", encoding="utf-8") as f:
            f.write(time.strftime("%H:%M:%S ") + words + "\n")
    except Exception:
        pass


class Listener:
    def __init__(self):
        self.proc = None
        self.lines = queue.Queue()

    def start(self):
        self.stop()
        if sys.platform != "win32":
            self.lines.put("ERR|Voice typing uses Windows' speech recognition.")
            return
        hidden = subprocess.STARTUPINFO()
        hidden.dwFlags |= subprocess.STARTF_USESHOWWINDOW
        import tempfile
        grammar_file = os.path.join(tempfile.gettempdir(), "omnibasic_grammar.xml")
        free_file = os.path.join(tempfile.gettempdir(), "omnibasic_grammar_free.xml")
        try:
            with open(grammar_file, "w", encoding="utf-8") as f:
                f.write(build_srgs())
            with open(free_file, "w", encoding="utf-8") as f:
                f.write(build_srgs(free_quotes=True))
        except Exception:
            pass
        env = dict(os.environ, OMNI_PARENT_PID=str(os.getpid()), OMNI_WORDS="\n".join(vocabulary()),
                   OMNI_GRAMMAR=grammar_file, OMNI_GRAMMAR_FREE=free_file)
        self.proc = subprocess.Popen(["powershell", "-NoProfile", "-Command", DICTATE_SCRIPT],
                                     stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                     stdin=subprocess.DEVNULL, startupinfo=hidden, env=env)
        proc = self.proc

        def reader():
            for raw in iter(proc.stdout.readline, b""):
                if self.proc is proc:
                    self.lines.put(raw.decode("utf-8", "replace").strip())
        threading.Thread(target=reader, daemon=True).start()

    def stop(self):
        proc, self.proc = self.proc, None
        if proc and proc.poll() is None:
            try:
                proc.kill()
            except Exception:
                pass


# --------------------------------------------------------------- window --
class Screen:
    """Lets the interpreter print to the retro screen, draw and make sounds."""

    def __init__(self, app):
        self.app = app
        self.keys = []
        self.column = 0
        self.sleep_until = 0
        self.gfx = Graphics()

    def show_graphics(self, on):
        self.app.show_graphics(on)

    def tones(self, notes):
        """Play [(hertz, ms)] in the background; returns the total time."""
        total = sum(ms for _, ms in notes)
        if sys.platform == "win32":
            def player():
                import winsound
                for f, ms in notes:
                    try:
                        if 37 <= f <= 32767 and ms > 0:
                            winsound.Beep(int(f), int(ms))
                        else:
                            time.sleep(ms / 1000.0)
                    except Exception:
                        time.sleep(ms / 1000.0)
            threading.Thread(target=player, daemon=True).start()
        return total

    def write(self, text):
        if self.gfx.visible and not self.gfx.drawn:
            self.gfx.visible = False                 # nothing drawn yet: show the words instead
            self.app.show_graphics(False)
        self.app.put(text)

    def clear(self):
        self.app.text.delete("1.0", "end")

    def bell(self):
        self.app.root.bell()

    def log_error(self):
        write_error_log()

    def set_inverse(self, on):
        self.app.inverse = on


class OmniBasic:
    def __init__(self):
        self.root = tk.Tk()
        self.root.title("Omni BASIC - every 80s computer in one")
        self.root.configure(bg="#222")
        self.screen = Screen(self)
        self.basic = Interpreter(self.screen)
        self.listener = Listener()
        self.history, self.hist_pos = [], 0
        self.state = "ready"                     # ready / running / input
        self.machine = tk.StringVar(value="TRS-80 Color Computer")
        self.voice_on = tk.BooleanVar(value=False)
        self.voice_words = []

        bar = tk.Frame(self.root, bg="#222")
        bar.pack(fill="x", padx=8, pady=6)
        tk.Label(bar, text="Computer:", bg="#222", fg="white", font=("Segoe UI", 10)).pack(side="left")
        menu = tk.OptionMenu(bar, self.machine, *MACHINES, command=lambda _: self.boot())
        menu.config(font=("Segoe UI", 10), width=20)
        menu.pack(side="left", padx=6)
        tbtn = tk.Menubutton(bar, text="Translate to \u25be", font=("Segoe UI", 10, "bold"),
                             bg="#3a5a8c", fg="white", activebackground="#4a6fa8",
                             activeforeground="white", relief="raised", padx=8)
        tmenu = tk.Menu(tbtn, tearoff=0, font=("Segoe UI", 10))
        for name in MACHINES:
            tmenu.add_command(label=name, command=lambda n=name: self.translate_button(n))
        tbtn.config(menu=tmenu)
        tbtn.pack(side="left", padx=4)
        tk.Checkbutton(bar, text="Voice typing", variable=self.voice_on, command=self.toggle_voice,
                       bg="#222", fg="white", selectcolor="#444", activebackground="#222",
                       activeforeground="white", font=("Segoe UI", 10, "bold")).pack(side="left", padx=10)
        tk.Button(bar, text="Quit", command=self.quit).pack(side="right", padx=3)
        tk.Button(bar, text="Help", command=lambda: self.command("HELP")).pack(side="right", padx=3)
        tk.Button(bar, text="BREAK", command=self.break_program, bg="#a33", fg="white").pack(side="right", padx=3)
        tk.Button(bar, text="Reset", command=self.reset).pack(side="right", padx=3)

        bar2 = tk.Frame(self.root, bg="#222")
        bar2.pack(fill="x", padx=8, pady=(0, 6))
        self.push_to_talk = tk.BooleanVar(value=True)
        tk.Checkbutton(bar2, text="Push to talk (hold F2)",
                       variable=self.push_to_talk, bg="#222", fg="white", selectcolor="#444",
                       activebackground="#222", activeforeground="white",
                       font=("Segoe UI", 9)).pack(side="left")
        self.talk_btn = tk.Button(bar2, text="Hold to talk", bg="#2d6a3a", fg="white",
                                  activebackground="#3c8c4d", font=("Segoe UI", 10, "bold"), padx=12)
        self.talk_btn.pack(side="left", padx=10)
        self.voice_label = tk.Label(bar2, text="", bg="#222", fg="#9fd0a6", font=("Segoe UI", 9), anchor="w")
        self.voice_label.pack(side="left", fill="x", expand=True)
        self.talk_btn.bind("<ButtonPress-1>", lambda e: self.talk(True))
        self.talk_btn.bind("<ButtonRelease-1>", lambda e: self.talk(False))
        self.root.bind_all("<KeyPress-F2>", lambda e: self.talk(True))
        self.root.bind_all("<KeyRelease-F2>", lambda e: self.talk(False))
        self.talking = False
        self.talk_until = 0.0

        self.border = tk.Frame(self.root, padx=26, pady=22)
        self.border.pack(fill="both", expand=True, padx=8, pady=(0, 8))
        self.text = tk.Text(self.border, wrap="char", relief="flat", highlightthickness=0,
                            insertwidth=10, undo=False)
        self.text.pack(fill="both", expand=True)
        self.gfx_label = tk.Label(self.border, bg="#000000", bd=0)
        self.gfx_image = None
        self.hide_gfx_on_key = False
        self.gfx_label.bind("<Button-1>", lambda e: self.hide_picture())
        self.text.bind("<Key>", self.on_key)
        self.text.bind("<Return>", self.on_return)
        self.text.bind("<BackSpace>", self.on_backspace)
        self.text.bind("<Up>", lambda e: self.recall(-1))
        self.text.bind("<Down>", lambda e: self.recall(1))
        self.text.bind("<<Paste>>", self.on_paste)
        self.text.bind("<Escape>", lambda e: (self.break_program(), "break")[1])
        self.text.bind("<Control-c>", lambda e: (self.break_program(), "break")[1])
        self.root.protocol("WM_DELETE_WINDOW", self.quit)
        self.root.report_callback_exception = self.oops
        self.boot()
        if os.path.isfile(os.path.join(PROGRAM_DIR, "AUTOSAVE.bas")):
            self.put('YOUR LAST PROGRAM WAS KEPT.\nTYPE LOAD "AUTOSAVE" TO GET IT BACK.\n')
            self.prompt()
        self.text.focus_set()
        self.root.after(100, self.poll_voice)
        self.root.after(60, self.render_graphics)

    # -- graphics --
    def show_graphics(self, on):
        g = self.screen.gfx
        if on:
            g.dirty = True
            self.gfx_label.place(x=0, y=0, relwidth=1, relheight=1)
            self.gfx_label.lift()
        else:
            self.gfx_label.place_forget()
            self.hide_gfx_on_key = False

    def hide_picture(self):
        if self.state == "ready":
            self.screen.gfx.visible = False
            self.show_graphics(False)
            self.text.focus_set()

    def render_graphics(self):
        g = self.screen.gfx
        if g.visible and g.dirty:
            g.dirty = False
            base = tk.PhotoImage(width=g.w, height=g.h)
            pal = PALETTE
            rows = []
            for y in range(g.h):
                row = g.pix[y * g.w:(y + 1) * g.w]
                rows.append("{" + " ".join(pal.get(p, "#ffffff") for p in row) + "}")
            base.put(" ".join(rows))
            aw = max(1, self.border.winfo_width() - 52)
            ah = max(1, self.border.winfo_height() - 44)
            zoom = max(1, min(aw // g.w, ah // g.h))
            self.gfx_image = base.zoom(zoom, zoom) if zoom > 1 else base
            self.gfx_label.config(image=self.gfx_image)
        self.root.after(60, self.render_graphics)

    # -- screen --
    def boot(self):
        self.break_program(quiet=True)
        m = MACHINES[self.machine.get()]
        self.m = m
        self.basic.dialect = DIALECT_OF_MACHINE.get(self.machine.get(), "coco")
        self.screen.gfx.visible = False
        self.show_graphics(False)
        self.border.config(bg=m["border"])
        self.text.config(bg=m["bg"], fg=m["fg"], insertbackground=m["fg"],
                         font=("Courier New", m["size"], "bold"), width=m["cols"], height=22)
        self.text.delete("1.0", "end")
        self.put(m["banner"])
        self.prompt()

    def put(self, s):
        if getattr(self, "inverse", False):
            self.text.tag_configure("inv", background=self.m["fg"], foreground=self.m["bg"])
            self.text.insert("end", s, "inv")
        else:
            self.text.insert("end", s)
        self.text.see("end")
        last = self.text.get("end-1c linestart", "end-1c")
        self.screen.column = len(last)

    def prompt(self):
        self.state = "ready"
        self.inverse = False
        g = self.screen.gfx
        if g.visible and not g.drawn:                # a blank picture: just go back to text
            g.visible = False
            self.show_graphics(False)
        if g.visible:
            self.hide_gfx_on_key = True              # keep the picture until a key is pressed
            self.voice_label.config(text="Picture finished - press any key (or click it) for the text screen",
                                    fg="#e0c060")
        if self.screen.column:
            self.put("\n")
        self.put(self.m["prompt"] + "\n" if not self.m["prompt"].endswith((">", "]")) else self.m["prompt"])
        self.mark_input()

    def mark_input(self):
        self.text.mark_set("inp", "end-1c")
        self.text.mark_gravity("inp", "left")
        self.text.mark_set("insert", "end")

    # -- typing --
    def on_key(self, e):
        if self.hide_gfx_on_key and self.state == "ready":
            self.hide_picture()
            return "break"
        if e.keysym in ("Left", "Right", "Home", "End", "Prior", "Next") or (e.state & 4 and e.keysym != "v"):
            return
        if self.state == "running":
            if e.char:
                self.screen.keys.append(e.char.upper() if self.m["upper"] else e.char)
            return "break"
        if self.text.compare("insert", "<", "inp"):
            self.text.mark_set("insert", "end")
        if e.char and e.char.isprintable() and self.m["upper"]:
            self.text.insert("insert", e.char.upper())
            self.text.see("insert")
            return "break"

    def on_backspace(self, e):
        if self.state == "running" or self.text.compare("insert", "<=", "inp"):
            return "break"

    def recall(self, d):
        if self.state != "ready" or not self.history:
            return "break"
        self.hist_pos = max(0, min(len(self.history), self.hist_pos + d))
        self.text.delete("inp", "end-1c")
        if self.hist_pos < len(self.history):
            self.text.insert("end", self.history[self.hist_pos])
        return "break"

    def on_paste(self, e):
        """Paste safely: clean the text up, then type it in one line at a time."""
        try:
            clip = self.root.clipboard_get()
        except Exception:
            return "break"
        try:
            clip = clean_text(clip)
            lines = clip.split("\n")
            last = lines.pop()                       # text after the last line break stays on the line
            self.paste_queue = getattr(self, "paste_queue", []) + [(l, True) for l in lines]
            if last:
                self.paste_queue.append((last, False))
            self.feed_paste()
        except Exception:
            write_error_log()
        return "break"

    def feed_paste(self):
        """Type the next pasted line once OmniBasic is ready for it."""
        if not getattr(self, "paste_queue", None):
            return
        if self.state == "running":
            self.root.after(50, self.feed_paste)     # wait for the program to finish
            return
        line, enter = self.paste_queue.pop(0)
        self.text.mark_set("insert", "end")
        self.text.insert("end", line.upper() if self.m["upper"] else line)
        if enter:
            self.on_return(None)
        if self.paste_queue:
            self.root.after(20, self.feed_paste)

    def on_return(self, e):
        if self.state == "running":
            self.screen.keys.append("\r")
            return "break"
        line = self.text.get("inp", "end-1c")
        self.voice_words = []
        self.text.insert("end", "\n")
        self.screen.column = 0
        if self.state == "input":
            self.basic.give_input(line)
            self.state = "running"
            self.run_loop()
            return "break"
        if line.strip():
            self.history.append(line)
            self.hist_pos = len(self.history)
        self.command(line)
        return "break"

    # -- commands --
    def command(self, line):
        s = line.strip()
        up = s.upper()
        if not s:
            self.mark_input()
            return
        try:
            m = re.match(r"^(\d+)\s*(.*)$", s)
            if m:                                      # a program line
                n, rest = int(m.group(1)), m.group(2)
                if rest.strip():
                    tokenize(rest)
                    self.basic.program[n] = rest.strip()
                else:
                    self.basic.program.pop(n, None)
                self.autosave()
                self.mark_input()
                return
            word = up.split()[0] if up.split() else ""
            arg = s[len(word):].strip().strip('"')
            if word == "RUN":
                line_no = int(arg) if arg.isdigit() else None
                if arg and not arg.isdigit():
                    self.load(arg)
                if self.basic.start(line_no):
                    self.state = "running"
                    self.run_loop()
                    return
            elif word == "LIST":
                self.list_program(arg)
            elif word == "NEW":
                self.basic.program.clear()
                self.basic.reset_vars()
            elif word == "SAVE" or word == "CSAVE":
                self.save(arg)
            elif word in ("LOAD", "CLOAD"):
                self.load(arg)
            elif word in ("DIR", "CATALOG", "FILES"):
                self.directory()
            elif word in ("BYE", "QUIT", "SYSTEM", "EXIT"):
                self.quit()
                return
            elif word == "TRANSLATE":
                self.translate_to(arg.upper().replace(" ", "").replace("-", ""))
            elif word == "HELP":
                self.put(HELP_TEXT)
            else:                                      # PRINT 2+2 and friends
                self.basic.run_immediate(s)
                self.state = "running"
                self.run_loop()
                return
        except BasicError as e:
            self.put("?%s\n" % e)
        except Exception as e:
            self.put("?ERROR %s\n" % e)
        self.prompt()

    def translate_button(self, machine):
        """The Translate button: rewrite the program for that computer and list it."""
        key = next(k for k, v in TARGETS.items() if v[0] == machine)
        try:
            if not self.basic.program:
                self.put("\n?NO PROGRAM TO TRANSLATE\n")
                self.prompt()
                return
            self.translate_to(key, show_list=True)
        except Exception:
            write_error_log()
            self.put("\n?COULD NOT TRANSLATE\n")
        self.prompt()
        self.text.focus_set()

    def translate_to(self, target, show_list=False):
        if target not in TARGETS:
            self.put("TRANSLATE TO: COCO TRS80 C64 APPLE\n  SPECTRUM TI PC\n")
            return
        if not self.basic.program:
            raise BasicError("NO PROGRAM TO TRANSLATE")
        machine, dialect = TARGETS[target]
        new, notes = translate(self.basic.program, dialect)
        self.basic.program = new
        self.machine.set(machine)
        self.boot()
        self.state = "ready"
        self.put("TRANSLATED FOR %s.\n" % machine.upper())
        for note in notes:
            self.put("NOTE " + note + "\n")
        if show_list:
            self.list_program("")
        else:
            self.put("TYPE LIST TO SEE IT.\n")

    def autosave(self):
        """Every line you enter is kept in AUTOSAVE, so nothing is lost if something goes wrong."""
        try:
            os.makedirs(PROGRAM_DIR, exist_ok=True)
            with open(os.path.join(PROGRAM_DIR, "AUTOSAVE.bas"), "w", encoding="utf-8") as f:
                for n in sorted(self.basic.program):
                    f.write("%d %s\n" % (n, self.basic.program[n]))
        except Exception:
            pass

    def list_program(self, arg):
        lo, hi = 0, 10 ** 9
        m = re.match(r"^(\d*)\s*-?\s*(\d*)$", arg)
        if arg and m:
            lo = int(m.group(1)) if m.group(1) else 0
            hi = int(m.group(2)) if m.group(2) else (lo if "-" not in arg else 10 ** 9)
        for n in sorted(self.basic.program):
            if lo <= n <= hi:
                self.put("%d %s\n" % (n, self.basic.program[n]))

    def save(self, name):
        if not name:
            raise BasicError("MISSING FILE NAME")
        os.makedirs(PROGRAM_DIR, exist_ok=True)
        path = os.path.join(PROGRAM_DIR, re.sub(r"[^\w\- ]", "", name) + ".bas")
        with open(path, "w", encoding="utf-8") as f:
            for n in sorted(self.basic.program):
                f.write("%d %s\n" % (n, self.basic.program[n]))
        self.put("SAVED %s\n" % os.path.basename(path))

    def load(self, name):
        if not name:
            raise BasicError("MISSING FILE NAME")
        base = re.sub(r"[^\w\- ]", "", name)
        for cand in (base + ".bas", base + ".BAS", base, base + ".txt"):
            path = os.path.join(PROGRAM_DIR, cand)
            if os.path.isfile(path):
                break
        else:
            raise BasicError("FILE NOT FOUND")
        self.basic.program.clear()
        with open(path, encoding="utf-8", errors="replace") as f:
            for line in f:
                m = re.match(r"^\s*(\d+)\s*(.*)$", line.rstrip())
                if m and m.group(2):
                    self.basic.program[int(m.group(1))] = m.group(2)
        self.put("LOADED %s\n" % os.path.basename(path))

    def directory(self):
        names = sorted(f for f in os.listdir(PROGRAM_DIR) if f.lower().endswith(".bas")) \
            if os.path.isdir(PROGRAM_DIR) else []
        self.put(("\n".join(n[:-4] for n in names) + "\n") if names else "NO SAVED PROGRAMS YET\n")

    # -- running --
    def run_loop(self):
        if self.state != "running":
            return
        if time.time() < self.screen.sleep_until:
            self.root.after(20, self.run_loop)
            return
        r = self.basic.step(3000)
        if r == "input":
            self.state = "input"
            self.mark_input()
            return
        if r in ("more", "sleep"):
            self.root.after(1, self.run_loop)
            return
        self.prompt()

    def break_program(self, quiet=False):
        if self.state in ("running", "input"):
            self.basic.running = False
            self.basic.waiting = None
            self.state = "ready"
            if not quiet:
                self.put("\nBREAK\n")
                self.prompt()

    # -- voice typing --
    def toggle_voice(self):
        if self.voice_on.get():
            self.voice_label.config(text="starting...", fg="#e0c060")
            self.listener.start()
        else:
            self.listener.stop()
            self.voice_label.config(text="")

    def poll_voice(self):
        try:
            while True:
                line = self.listener.lines.get_nowait()
                if line.startswith("INFO|"):
                    log_voice("(" + line[5:] + ")")
                    continue
                if line == "READY":
                    self.voice_label.config(text="listening - say \"ten print hello world\"", fg="#9fd0a6")
                elif line.startswith("ERR|"):
                    self.voice_label.config(text="voice problem: " + line[4:], fg="#ff9c9c")
                    self.voice_on.set(False)
                elif line.startswith(("LOW|", "MISS|")) and self.voice_on.get():
                    if line.startswith("LOW|"):
                        log_voice("(not sure, skipped) " + line[4:])
                    self.voice_miss()
                elif line.startswith("HEARD|") and self.voice_on.get():
                    if self.push_to_talk.get() and not self.talking and time.time() > self.talk_until:
                        log_voice("(ignored - talk key not held) " + line[6:])
                    elif len(line[6:].split()) > 14:          # a long ramble is never a BASIC line
                        log_voice("(too long, skipped) " + line[6:])
                        self.voice_miss()
                    else:
                        self.voice_misses = []
                        self.spoken(line[6:])
        except queue.Empty:
            pass
        self.root.after(100, self.poll_voice)

    def voice_miss(self):
        """Count garbled results. Several in a row means the listener has got
        confused, so restart it quietly - just like pressing Reset."""
        now = time.time()
        misses = [t for t in getattr(self, "voice_misses", []) if now - t < 20] + [now]
        self.voice_misses = misses
        if len(misses) >= 4 and now - getattr(self, "last_auto_restart", 0) > 30:
            self.voice_misses = []
            self.last_auto_restart = now
            log_voice("(auto-restart: too many garbled results)")
            self.listener.start()
            self.voice_label.config(text="voice got muddled - restarted listening", fg="#e0c060")

    def talk(self, down):
        """Push to talk: hold F2 (or the button) while you speak."""
        if down and not self.voice_on.get():
            self.voice_on.set(True)
            self.toggle_voice()
        if down and not self.talking:
            self.talking = True
            self.talk_btn.config(text="Listening...", bg="#c0392b")
        elif not down and self.talking:
            self.talking = False
            self.talk_until = time.time() + 2.5      # the words arrive just after you let go
            self.talk_btn.config(text="Hold to talk", bg="#2d6a3a")

    def reset(self):
        """Unstick everything: stop the program, clear the line, restart listening.
        (Your program is kept - type NEW to wipe it.)"""
        self.break_program(quiet=True)
        self.voice_words = []
        self.screen.keys.clear()
        self.text.delete("inp", "end-1c") if self.state == "ready" else None
        self.put("\nRESET - PROGRAM KEPT (NEW ERASES IT)\n")
        self.prompt()
        if self.voice_on.get():
            self.listener.start()
            self.voice_label.config(text="restarting voice...", fg="#e0c060")
        self.text.focus_set()

    def spoken(self, words):
        """Voice typing: what you say builds up on the line; nothing is entered
        until you say "enter" (or press Enter), so you can see it first."""
        log_voice(words)
        filler = {"um", "uh", "the", "a", "and", "hmm", "mm", "okay", "ok", "please", "now"}
        parts = words.lower().replace(".", " ").replace(",", " ").split()
        while parts and parts[0] in filler:
            parts.pop(0)
        while len(parts) > 1 and parts[-1] in filler:
            parts.pop()
        said = " ".join(parts)
        if said.endswith("enter") and said != "enter":
            said = said[:-5].rstrip() + " enter"
        if self.state == "running":
            if said in ("stop", "break", "end", "escape"):
                self.break_program()
            return
        if said in ("enter", "okay enter", "ok enter", "return", "go", "do it", "yes enter"):
            if self.voice_words:
                self.voice_words = []
                self.on_return(None)
            self.voice_label.config(text="entered", fg="#9fd0a6")
            return
        if said in ("scratch that", "clear line", "erase", "delete that", "cancel", "start over"):
            self.voice_words = []
            self.text.delete("inp", "end-1c")
            self.voice_label.config(text="line erased - say it again", fg="#e0c060")
            return
        if said in ("run", "list", "dir") and \
                self.voice_words in ([], ["home"], ["new"], ["clear screen"], ["cls"]):
            self.voice_words = []
            line, _ = speech_to_basic(said)          # one-word commands go straight in
            self.text.delete("inp", "end-1c")
            self.text.insert("end", line)
            self.on_return(None)
            self.voice_label.config(text='heard: "%s"' % words, fg="#9fd0a6")
            return
        first = said.split()[0] if said else ""
        if not self.voice_words and first not in NUMBER_STARTS and \
                said not in ("home", "new", "clear screen", "cls"):
            log_voice("(no line number yet, skipped) " + said)   # chatter, not a BASIC line
            self.voice_miss()
            return
        ends_with_enter = said.endswith(" enter")
        if ends_with_enter:
            said = said[:-6]
        self.voice_words.append(said)                 # pauses just add more to the line
        line, _ = speech_to_basic(" ".join(self.voice_words))
        self.text.delete("inp", "end-1c")
        self.text.insert("end", line)
        self.text.see("end")
        if ends_with_enter:
            self.voice_words = []
            self.on_return(None)
            self.voice_label.config(text='heard: "%s" - entered' % words, fg="#9fd0a6")
        else:
            self.voice_label.config(text='heard "%s"  ->  %s     (say ENTER, or SCRATCH THAT)' % (words, line),
                                    fg="#9fd0a6")

    def oops(self, *exc):
        """Any unexpected problem: keep running, note it in the error log."""
        import traceback
        try:
            with open(ERROR_LOG, "a", encoding="utf-8") as f:
                f.write("\n" + time.strftime("%Y-%m-%d %H:%M:%S") + "\n" + "".join(traceback.format_exception(*exc)))
        except Exception:
            pass
        try:
            self.put("\n?OMNIBASIC HIT A SNAG: %s\n(SAVED IN OMNIBASIC_ERROR_LOG.TXT)\n" % exc[1])
            self.prompt()
        except Exception:
            pass

    def quit(self):
        self.listener.stop()
        self.root.destroy()

    def run(self):
        self.root.mainloop()


if __name__ == "__main__":
    try:
        OmniBasic().run()
    except Exception:
        write_error_log()
        raise
