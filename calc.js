.pragma library

// Small calculator for the launcher: + - * / % ^ ( ), percentages, pi, e and a few
// functions. A real parser rather than eval(), so typed text is never run as code.
// Returns a string, or "" if the input isn't a calculation.

const functions = { sqrt: Math.sqrt, abs: Math.abs, round: Math.round, floor: Math.floor, ceil: Math.ceil,
    sin: Math.sin, cos: Math.cos, tan: Math.tan, ln: Math.log, log: Math.log10 };
const constants = { pi: Math.PI, e: Math.E };

function tokenize(src) {
    const re = /\s*(?:(\d+\.?\d*|\.\d+)|([a-z]+)|(\*\*|[-+*\/%^()]))/iy;
    const out = [];
    src = src.trim();
    while (re.lastIndex < src.length) {
        const m = re.exec(src);
        if (!m) return null;
        out.push(m[1] !== undefined ? Number(m[1]) : (m[2] ?? m[3]).toLowerCase().replace("**", "^"));
    }
    return out;
}

function evaluate(src) {
    src = src.replace(/^=/, "");
    const t = tokenize(src);
    if (!t || t.length < 2) return "";
    let i = 0;

    function sum() {
        let v = product();
        while (t[i] === "+" || t[i] === "-") v = t[i++] === "+" ? v + product() : v - product();
        return v;
    }
    function product() {
        let v = unary();
        while (t[i] === "*" || t[i] === "/" || t[i] === "%") {
            const op = t[i++], r = unary();
            v = op === "*" ? v * r : op === "/" ? v / r : v % r;
        }
        return v;
    }
    function unary() {
        if (t[i] === "-") { i++; return -unary(); }
        if (t[i] === "+") { i++; return unary(); }
        return power();
    }
    function power() {
        const v = postfix();
        if (t[i] !== "^") return v;
        i++;
        return Math.pow(v, unary());
    }
    // "20%" is a percentage unless a value follows, as in "20 % 3".
    function postfix() {
        let v = atom();
        while (t[i] === "%" && (t[i + 1] === undefined || /^[-+*\/^)%]$/.test(t[i + 1]))) { i++; v /= 100; }
        return v;
    }
    function atom() {
        const x = t[i++];
        if (typeof x === "number") return x;
        if (x === "(") return closing(sum());
        if (constants.hasOwnProperty(x)) return constants[x];
        if (functions.hasOwnProperty(x) && t[i] === "(") { i++; return functions[x](closing(sum())); }
        throw "syntax";
    }
    function closing(v) { if (t[i++] !== ")") throw "syntax"; return v; }

    try {
        const v = sum();
        if (i !== t.length || !isFinite(v)) return "";
        return String(Number(v.toPrecision(12)));   // hides 0.1 + 0.2 = 0.30000000000000004
    } catch (e) { return ""; }
}
