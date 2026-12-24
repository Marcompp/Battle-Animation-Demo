"""The part of sim.py's rules that a pairing can reach, so the cache only re-fights what changed.

A fight between two fighters can only run the code for the skills one of them has. For that set
of skills, this strips everything else out of sim.py's syntax tree; sim.py hashes what is left.
A new skill's code is stripped out for everyone who lacks it, so their keys stay the same.
Nothing has to be tagged or version-bumped. Comments and layout don't count either.

What is stripped, for a skill nobody in the pairing has:
- `"x" in ....skills` / `in mods` (False), `s.ch(f, "x")` (False), `== "x"` (False)
- "x" in lists and tuples, such as ORDER
- then whatever that leaves dead: branches, flags that can no longer be set, and functions and
  constants that nothing reads

Anything it doesn't recognize is kept, which only costs a re-fight. So write a skill check in one
of the forms above, and keep a new skill's state in a flag that starts False or 0.

The one way to get stale results: handing a skill to code that checks for it, by a route that
isn't seen here. Name it in a set literal, `.add("x")` or a plain `name = "x"`.

There are over 100,000 distinct skill sets, so every stripped subtree is remembered under the only
things that can change it: which of the skills it names are present, and which of its flags are dead.
"""
import ast, hashlib

# what a fight starts from: anything sim.py's job() doesn't reach (loading, caching) is ignored
ROOT = "job"
NONE = frozenset()

class Info:
    """What a stripped subtree does, gathered from its children so nothing has to be walked again."""
    __slots__ = ("h", "uses", "once", "twice", "falsy", "zeroed", "inits", "stores", "granted", "calls")
    SETS = ("uses", "falsy", "zeroed", "inits", "stores", "granted")

def _is_const(n): return isinstance(n, ast.Constant)
def _falsy(n): return _is_const(n) and not n.value
def _pure(n):
    """True if skipping this expression can't change anything (a call might roll the dice)."""
    return not n.info.calls

def _done(n, kids):
    """Gives a new node its Info."""
    i = Info()
    for k in Info.SETS: setattr(i, k, NONE)
    i.once = i.twice = NONE; i.calls = isinstance(n, (ast.Call, ast.NamedExpr))
    for c in kids:
        c = c.info
        for k in Info.SETS:
            v = getattr(c, k)
            if v: setattr(i, k, getattr(i, k) | v)
        if c.once or c.twice:
            i.twice = i.twice | c.twice | (i.once & c.once); i.once = i.once | c.once
        i.calls = i.calls or c.calls
    text = [type(n).__name__]
    for name in n._fields:
        v = getattr(n, name, None)
        if isinstance(v, ast.AST): text.append(v.info.h.hex() if hasattr(v, "info") else type(v).__name__)
        elif isinstance(v, list):
            text.append("[" + ",".join(x.info.h.hex() if hasattr(x, "info") else
                                       type(x).__name__ if isinstance(x, ast.AST) else repr(x) for x in v) + "]")
        else: text.append(repr(v))
    i.h = hashlib.blake2b(" ".join(text).encode(), digest_size=16).digest()

    if isinstance(n, ast.Name):
        if isinstance(n.ctx, ast.Load): i.uses = frozenset([n.id])
        elif isinstance(n.ctx, ast.Store): i.once = frozenset([n.id])
    elif isinstance(n, ast.Attribute):
        i.uses = i.uses | {n.attr}
        if isinstance(n.ctx, ast.Store): i.stores = i.stores | {n.attr}
    elif isinstance(n, ast.Assign):
        if _falsy(n.value):
            v = n.value.value
            i.falsy = frozenset((t.id, repr(v), v) for t in n.targets if isinstance(t, ast.Name))
            i.zeroed = frozenset((t.attr, repr(v), v) for t in n.targets if isinstance(t, ast.Attribute))
            i.stores = i.stores - {a for a, _, _ in i.zeroed}
        elif _is_const(n.value) and isinstance(n.value.value, str): i.granted = i.granted | {n.value.value}
    elif isinstance(n, ast.Set):
        i.granted = i.granted | {e.value for e in n.elts if _is_const(e) and isinstance(e.value, str)}
    elif isinstance(n, ast.BinOp) and isinstance(n.op, ast.Sub):
        i.granted = n.left.info.granted  # `mods - {"x"}` takes x away, it doesn't hand it out
    elif isinstance(n, ast.Call) and isinstance(n.func, ast.Attribute) and n.func.attr == "add":
        i.granted = i.granted | {e.value for e in n.args if _is_const(e) and isinstance(e.value, str)}
    elif isinstance(n, ast.FunctionDef):
        if n.name == "__init__": i.inits = i.inits | i.zeroed
        else: i.stores = i.stores | {a for a, _, _ in i.zeroed}
        i.zeroed = i.falsy = i.once = i.twice = NONE  # locals end here
    n.info = i
    return n

def _const(v): return _done(ast.Constant(value=v, kind=None), ())

class Rules:
    """sim.py's source, ready to be cut down for any set of skills."""
    def __init__(s, source, known):
        s.known = frozenset(known)
        s.tree = ast.parse(source[:source.index('\nif __name__ ==')])
        s.memo = {}
        s._scan(s.tree)

    def _scan(s, n):
        """Notes on every node the skill names and the flags inside it."""
        skills = {n.value} if _is_const(n) and isinstance(n.value, str) and n.value in s.known else set()
        keys = set()
        if isinstance(n, ast.Name): keys.add(("local", n.id))
        elif isinstance(n, ast.Attribute): keys.add(("attr", n.attr))
        for c in ast.iter_child_nodes(n):
            if c._fields:
                s._scan(c); skills |= c.skills; keys |= c.keys
        n.skills = frozenset(skills); n.keys = frozenset(keys)

    def _build(s, n, have, env):
        """n with the dead code taken out: a node, a list of statements in its place, or None."""
        if not n._fields: return n  # Load, Add and the like
        key = (id(n), n.skills & have,
               frozenset((k, repr(env[k])) for k in n.keys if k in env) if env else NONE)
        if key not in s.memo:
            s.memo[key] = s._function(n, have, env) if isinstance(n, ast.FunctionDef) else s._strip(n, have, env)
        return s.memo[key]

    def _function(s, n, have, env):
        env = {k: v for k, v in env.items() if k[0] == "attr"}
        while True:  # a local found to be dead can leave another one dead
            new = s._strip(n, have, env, keep=True)
            values = {}; stored = set(); seen = set()
            for stmt in new.body:
                i = stmt.info
                seen |= (stored & i.once) | i.twice; stored |= i.once
                for name, _, v in i.falsy: values[name] = v
            found = {("local", k): v for k, v in values.items() if k in stored and k not in seen and ("local", k) not in env}
            if not found: break
            env.update(found)
        if not new.body:
            new.body = [_done(ast.Pass(), ())]; _done(new, [new.args, *new.body, *new.decorator_list])
        return new

    def _strip(s, n, have, env, keep=False):
        lacks = lambda e: _is_const(e) and isinstance(e.value, str) and e.value in s.known and e.value not in have
        fields = {}; kids = []
        for name in n._fields:
            v = getattr(n, name, None)
            if isinstance(v, list):
                if name == "elts" and isinstance(n, (ast.Tuple, ast.List)) and isinstance(n.ctx, ast.Load):
                    # "x", or a tuple led by it, such as ("lock-in", condition); before building, which would strip the "x" off
                    v = [e for e in v if not (lacks(e) or (isinstance(e, ast.Tuple) and e.elts and lacks(e.elts[0])))]
                out = []
                for c in v:
                    c = s._build(c, have, env) if isinstance(c, ast.AST) else c
                    if isinstance(c, list): out += c
                    elif c is not None: out.append(c)
                fields[name] = out; kids += [c for c in out if isinstance(c, ast.AST) and c._fields]
            elif isinstance(v, ast.AST):
                c = s._build(v, have, env); fields[name] = c
                if c._fields: kids.append(c)
            else: fields[name] = v
        new = type(n)(**fields)
        if keep: return _done(new, kids)

        if isinstance(n, ast.Name) and isinstance(n.ctx, ast.Load) and ("local", n.id) in env:
            return _const(env["local", n.id])
        if isinstance(n, ast.Attribute) and isinstance(n.ctx, ast.Load) and ("attr", n.attr) in env:
            return _const(env["attr", n.attr])

        if isinstance(new, ast.Assign):
            targets = [t for t in new.targets if not (
                (isinstance(t, ast.Name) and ("local", t.id) in env) or (isinstance(t, ast.Attribute) and ("attr", t.attr) in env))]
            if not targets: return None if _pure(new.value) else _done(ast.Expr(value=new.value), [new.value])
            if len(targets) < len(new.targets):
                new.targets = targets; return _done(new, targets + [new.value])
        elif isinstance(new, ast.Compare) and len(new.ops) == 1:
            op, left, right = new.ops[0], new.left, new.comparators[0]
            if isinstance(op, (ast.In, ast.NotIn)):
                skills = (isinstance(right, ast.Attribute) and right.attr == "skills") or (isinstance(right, ast.Name) and right.id == "mods")
                empty = isinstance(right, (ast.Tuple, ast.List)) and not right.elts
                if (skills and lacks(left)) or (empty and _pure(left)): return _const(isinstance(op, ast.NotIn))
            if isinstance(op, (ast.Eq, ast.NotEq)):
                if (lacks(right) and _pure(left)) or (lacks(left) and _pure(right)): return _const(isinstance(op, ast.NotEq))
        elif isinstance(new, ast.Call):
            if isinstance(new.func, ast.Attribute) and new.func.attr == "ch" and len(new.args) == 2 and lacks(new.args[1]):
                return _const(False)
        elif isinstance(new, ast.BoolOp):
            stop = isinstance(new.op, ast.Or)  # the truth value that ends the chain
            out = []
            for v in new.values:
                if _is_const(v) and bool(v.value) != stop: continue  # changes nothing
                out.append(v)
                if _is_const(v): break  # the rest is never reached
            # a constant that ends the chain also swallows whatever before it has no side effects
            while len(out) > 1 and _is_const(out[-1]) and _pure(out[-2]): del out[-2]
            if not out: return _const(not stop)
            if len(out) == 1: return out[0]
            if len(out) < len(new.values):
                new.values = out; return _done(new, out)
        elif isinstance(new, ast.UnaryOp):
            if isinstance(new.op, ast.Not) and _is_const(new.operand): return _const(not new.operand.value)
        elif isinstance(new, ast.IfExp):
            if _is_const(new.test): return new.body if new.test.value else new.orelse
        elif isinstance(new, ast.If):
            if _is_const(new.test): return new.body if new.test.value else new.orelse
            if not new.body and not new.orelse and _pure(new.test): return None
            if not new.body:
                new.body = [_done(ast.Pass(), ())]; return _done(new, [new.test, *new.body, *new.orelse])
        return _done(new, kids)

    def _definitions(s, have, env):
        """The stripped top-level definitions and methods ROOT can reach, as (node, class, methods)."""
        top = []; parts = []  # top: (names it is known by, node, methods); parts: (name, node, class index)
        for n in s.tree.body:
            if isinstance(n, ast.ClassDef):
                methods = []; own = []
                for m in n.body:
                    built = s._build(m, have, env)
                    if isinstance(m, ast.FunctionDef) and not m.name.startswith("__"): methods.append((m.name, built))
                    elif built is not None: own.append(built)
                top.append(([n.name], n, own, methods))
            elif isinstance(n, (ast.FunctionDef, ast.Assign)):
                built = s._build(n, have, env)
                if built is None: continue
                names = [n.name] if isinstance(n, ast.FunctionDef) else [t.id for t in n.targets if isinstance(t, ast.Name)]
                top.append((names, n, [built], None))
        used = {ROOT}; kept = set(); grew = True
        def keep(node):
            nonlocal grew
            if id(node) not in kept: kept.add(id(node)); used.update(node.info.uses); grew = True
        while grew:
            grew = False
            for names, n, own, methods in top:
                if not used.intersection(names): continue
                for node in own: keep(node)
                for name, node in methods or ():
                    if name in used: keep(node)
        out = []
        for names, n, own, methods in top:
            if used.intersection(names):
                out.append((n, own, [node for _, node in methods if id(node) in kept] if methods is not None else None))
        return out

    def _reach(s, skills):
        have = frozenset(skills); env = {}
        while True:  # each strip can leave more code dead, or hand out another skill
            defs = s._definitions(have, env)
            nodes = [x for _, own, methods in defs for x in own + (methods or [])]
            inits = set().union(*[x.info.inits for x in nodes])
            stores = set().union(*[x.info.stores for x in nodes])
            found = {("attr", a): v for a, _, v in inits
                     if a not in stores and ("attr", a) not in env and len({r for b, r, _ in inits if b == a}) == 1}
            if found: env.update(found); continue
            more = set().union(*[x.info.granted for x in nodes]) & s.known - have
            if not more: return defs
            have |= more; env = {}

    def digest(s, skills):
        h = hashlib.blake2b(digest_size=16)
        for n, own, methods in s._reach(skills):
            h.update(f"{type(n).__name__} {getattr(n, 'name', '')} {len(own)} {len(methods or ())};".encode())
            for x in own + (methods or []): h.update(x.info.h)
        return h.digest()

    def module(s, skills):
        """The stripped code as a runnable syntax tree, to check it fights like the full one."""
        body = [x for x in s.tree.body if isinstance(x, (ast.Import, ast.ImportFrom))]
        for n, own, methods in s._reach(skills):
            if methods is None: body += own
            else:
                body.append(ast.ClassDef(name=n.name, bases=n.bases, keywords=n.keywords, decorator_list=n.decorator_list,
                                         body=own + methods or [ast.Pass()]))
        return ast.fix_missing_locations(ast.Module(body=body, type_ignores=[]))
