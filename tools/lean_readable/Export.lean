import Lean

/-! Render declarations from the live Lean frontend. The syntax tree supplies definition
bodies and source ranges. The environment supplies theorem parameters, including
section variables and implicit parameters that are absent from the source header. -/

open Lean Elab Meta

namespace LeanReadable

def excerpt (src : String) (s : Syntax) : String :=
  match s.getRange? with
  | some r => String.Pos.Raw.extract src r.start r.stop
  | none => ""

def indent (s : String) := "  " ++ s.replace "\n" "\n  "

/-- Only interpret known parser nodes. Keep an unfamiliar notation's own spelling. -/
partial def term (src : String) (s : Syntax) : String := Id.run do
  let k := s.getKind
  let sub := term src
  if k == ``Parser.Term.app then
    let args := s[1].getArgs.map fun a =>
      if a.isOfKind ``Parser.Term.paren then sub a[1] else sub a
    return sub s[0] ++ "(" ++ String.intercalate ", " args.toList ++ ")"
  if k == ``Parser.Term.paren then return "(" ++ sub s[1] ++ ")"
  if k == ``Parser.Term.proj then return sub s[0] ++ "." ++ excerpt src s[2]
  if k == `termIfThenElse then
    return "if " ++ sub s[1] ++ " then\n" ++ indent (sub s[3]) ++ "\nelse\n" ++ indent (sub s[5])
  if k == ``Parser.Term.fun && s[1].isOfKind ``Parser.Term.basicFun then
    let f := s[1]
    if f[1].getNumArgs == 0 then
      return "function(" ++ String.intercalate ", " (f[0].getArgs.map (excerpt src)).toList ++ ") => " ++ sub f[3]
  if k == ``Parser.Term.matchAlt then
    return "case " ++ sub s[1] ++ " => " ++ sub s[3]
  if k == ``Parser.Term.matchAlts then
    return String.intercalate "\n" (s[0].getArgs.map sub).toList
  if k == ``Parser.Term.match && s[1].getNumArgs == 0 && s[2].getNumArgs == 0 then
    return "match " ++ sub s[3] ++ "\n" ++ indent (sub s[5])
  if k == `«term_∧_» || k == `«term_∨_» || k == `«term_↔_» then
    let op := if k == `«term_∧_» then "and" else if k == `«term_∨_» then "or" else "if and only if"
    return "(" ++ sub s[0] ++ " " ++ op ++ " " ++ sub s[2] ++ ")"
  if k == `«term¬_» then return "not (" ++ sub s[1] ++ ")"
  if k == ``Parser.Term.forall || k == `«term∃_,_» || k == `Lean.«term∀__,_» || k == `Lean.«term∃__,_» then
    let last := s.getNumArgs - 1
    let bound := String.Pos.Raw.extract src (s[0].getTailPos?.getD 0) (s[last-1].getPos?.getD 0)
    let prefixText := if s[0].getAtomVal == "∀" then "for every " else "there exists "
    return "(" ++ prefixText ++ bound.trimAscii.toString ++ ", " ++ sub s[last] ++ ")"
  -- Keep delimiters, field names, literals and whitespace in source notation.
  -- Recurse only through ordinary term containers, never through quoted syntax.
  if k == nullKind || k == ``Parser.Term.tuple || k == `«term[_]» ||
     k == ``Parser.Term.typeAscription || k == ``Parser.Term.namedArgument ||
     k == ``Parser.Term.matchDiscr || k == ``Parser.Term.let || k == ``Parser.Term.letDecl ||
     k == ``Parser.Term.letIdDecl || k == ``Parser.Term.letPatDecl ||
     k == ``Parser.Term.arrow || k == ``Parser.Term.matchAltsWhereDecls ||
     k == ``Parser.Command.declValEqns ||
     (k.toString.startsWith "«term_" && s.getNumArgs == 3 && s[1].isAtom) then
    let some r := s.getRange? | return excerpt src s
    let mut pos := r.start
    let mut out := ""
    for child in s.getArgs do
      if let some cr := child.getRange? then
        out := out ++ String.Pos.Raw.extract src pos cr.start ++ sub child
        pos := cr.stop
    return out ++ String.Pos.Raw.extract src pos r.stop
  return excerpt src s

/-- Pretty printing first recovers Lean's notation and hygienic binder names.
Reparse it before translating calls, so precedence never depends on string splitting. -/
def displayExpr (e : Expr) : MetaM String := do
  let shown := (← ppExpr e).pretty 100
  match Parser.runParserCategory (← getEnv) `term shown with
  | .ok s => return term shown s
  | .error _ => return shown

def binderLabel (bi : BinderInfo) : String :=
  match bi with
  | .implicit | .strictImplicit => "implicit "
  | .instImplicit => "instance "
  | .default => ""

/-- Keep the branching structure of a proposition visible. Flatten only chains of
the same connective, and never unfold a named user predicate. -/
partial def conjuncts (op : Name) (e : Expr) : List Expr :=
  if e.isAppOfArity op 2 then
    conjuncts op e.appFn!.appArg! ++ conjuncts op e.appArg!
  else [e]

def freshBinder (n suggestion : Name) : MetaM Name := do
  let n := if n.hasMacroScopes || n.isAnonymous then suggestion else n
  return (← getLCtx).getUnusedName n

partial def claim (e : Expr) : MetaM String := do
  if let .forallE n ty body bi := e then
    let premise ← isProp ty
    let n ← freshBinder n (if premise then `h else `x)
    return ← withLocalDecl n bi ty fun x => do
      let head ← if premise && !body.hasLooseBVars then
        pure ("if " ++ (← claim ty) ++ " then")
      else pure ("for every " ++ binderLabel bi ++ (← displayExpr x) ++ " : " ++ (← displayExpr ty))
      return head ++ "\n" ++ indent (← claim (body.instantiate1 x))
  if e.isAppOfArity ``Exists 2 then
    if let .lam n ty body bi := e.appArg! then
      return ← withLocalDecl (← freshBinder n `x) bi ty fun x => do
        return "there exists " ++ (← displayExpr x) ++ " : " ++ (← displayExpr ty) ++ " such that\n" ++
          indent (← claim (body.instantiate1 x))
  for (op, label) in [(``And, "all of"), (``Or, "at least one of")] do
    if e.isAppOfArity op 2 then
      let children ← (conjuncts op e).mapM claim
      return label ++ "\n" ++ indent (String.intercalate "\n" children)
  return ← displayExpr e

def parameter (x : Expr) (ty : Expr) (bi : BinderInfo) (omitName := false) : MetaM String := do
  let premise ← isProp ty
  let label := if premise then "assume " else "given "
  let xName ← displayExpr x
  let name := if omitName && premise then "" else xName ++ " : "
  let descr ← if premise then claim ty else displayExpr ty
  return label ++ binderLabel bi ++ name ++ descr

partial def statement (e : Expr) : MetaM (List String) := do
  if let .forallE n ty body bi := e then
    let anon := n.hasMacroScopes && !body.hasLooseBVars
    return ← withLocalDecl (← freshBinder n `x) bi ty fun x => do
      return (← parameter x ty bi anon) :: (← statement (body.instantiate1 x))
  return ["then " ++ (← claim e)]

/-- Use the elaborated body for a proposition-valued definition whose source is
a logical expression. Keep matches, local helpers and executable code in source form. -/
def predicateView? (ci : ConstantInfo) (rhs : Syntax) : MetaM (Option (Array String)) := do
  unless rhs.isOfKind ``Parser.Command.declValSimple &&
      (rhs.getArgs.extract 2 rhs.getNumArgs).all (·.getRange?.isNone) do return none
  let some value := ci.value? | return none
  lambdaTelescope value fun xs body => do
    unless body.isForall || [``Exists, ``And, ``Or, ``Iff, ``Not].any body.isAppOf do return none
    unless ← isProp body do return none
    let params ← xs.mapM fun x => do
      let d ← x.fvarId!.getDecl
      parameter x d.type d.binderInfo
    return some (params ++ #["holds when", indent (← claim body)])

partial def collectDecls (s : Syntax) : Array Syntax :=
  if s.isOfKind ``Parser.Command.declaration then #[s]
  else if s.isOfKind ``Parser.Command.mutual then s[1].getArgs.flatMap collectDecls
  else if s.isOfKind ``Parser.Command.in then collectDecls s[2]
  else #[]

/-- Lean may put a recursive body in an auxiliary such as 'sort_correct._unary'.
Follow declaration-owned auxiliaries until their external references are visible. -/
def bodyRefs (env : Environment) (ci : ConstantInfo) : NameSet := Id.run do
  let mut seen := ci.getUsedConstantsAsSet.erase ci.name
  let mut pending := seen.toList.filter (ci.name.isPrefixOf ·)
  repeat
    let name :: rest := pending | break
    pending := rest
    if let some aux := env.find? name then
      for ref in aux.getUsedConstantsAsSet do
        unless ref == ci.name || seen.contains ref do
          seen := seen.insert ref
          if ci.name.isPrefixOf ref then pending := ref :: pending
  return seen

def renderDecl (ctx : Parser.InputContext) (ns : Name) (s : Syntax) : MetaM (Option Json) := do
  let d := s[1]
  let kw := d[0].getAtomVal
  unless ["theorem", "def", "abbrev"].contains kw do return none
  let src := ctx.inputString
  let id := d[1][0].getId
  let name := if (`_root_).isPrefixOf id then id.replacePrefix `_root_ .anonymous else ns ++ id
  let env ← getEnv
  let ci ← getConstInfo (if env.contains name then name else mkPrivateName env name)
  let sigEnd := (d[2].getTailPos? <|> d[1].getTailPos?).getD 0
  let sourceEnd := if kw == "theorem" then sigEnd else d.getTailPos?.getD sigEnd
  let modifiers := s[0].getArgs.extract 1 s[0].getNumArgs
  let start := (modifiers.findSome? (·.getPos?)) <|> d.getPos?
  let source := String.Pos.Raw.extract src (start.getD 0) sourceEnd
  let kind := if kw == "def" then "definition" else if kw == "abbrev" then "abbreviation" else kw
  let mut lines := #[kind ++ " " ++ name.toString]
  if kw == "theorem" then
    lines := lines ++ (← statement ci.type).toArray
  else if let some view ← predicateView? ci d[3] then
    lines := lines ++ view
  else
    let sig := d[2]
    for binder in sig[0].getArgs do
      lines := lines.push ("given " ++ excerpt src binder)
    if let some typeSpec := sig[1].getArgs[0]? then
      lines := lines.push ("returns " ++ term src typeSpec[1])
    else
      lines := lines.push ("Lean type " ++ (← displayExpr ci.type))
    let rhs := d[3]
    if rhs.isOfKind ``Parser.Command.declValSimple then
      lines := lines.push (term src rhs[1])
      -- Termination annotations and local 'where' definitions belong to the body.
      for extra in rhs.getArgs.extract 2 rhs.getNumArgs do
        if extra.getRange?.isSome then lines := lines.push (excerpt src extra)
    else
      lines := lines.push (term src rhs)
  let doc := (← findDocString? env ci.name).getD ""
  let line := (ctx.fileMap.toPosition (d.getPos?.getD 0)).line
  let body := bodyRefs env ci
  let refs := if kw == "theorem" then ci.type.getUsedConstantsAsSet else body
  return some <| Json.mkObj [
    ("identity", toJson ci.name.toString),
    ("proofReferences", toJson (if kw == "theorem" then
      (body.toList.filter (fun n => !refs.contains n)).map Name.toString
      else [])),
    ("references", toJson ((refs.erase ci.name).toList.map Name.toString)),
    ("name", toJson name.toString), ("kind", toJson kind), ("line", toJson line),
    ("doc", toJson doc), ("readable", toJson (String.intercalate "\n" lines.toList)),
    ("source", toJson source), ("type", toJson (← ppExpr ci.type).pretty)]

def checkMessages (msgs : MessageLog) : IO Unit := do
  if msgs.hasErrors then
    let mut errors := #[]
    for msg in msgs.toList do
      if msg.severity == .error then errors := errors.push (← msg.toString)
    throw <| IO.userError (String.intercalate "\n" errors.toList)

def renderFile (file : System.FilePath) : IO Json := do
  let ctx := Parser.mkInputContext (← IO.FS.readFile file) file.toString
  let (header, ps, msgs) ← Parser.parseHeader ctx
  let opts := Elab.async.set {} false
  let moduleName := (← searchModuleNameOfFileName file [← IO.currentDir]).getD (Name.mkSimple (file.fileStem.getD "Main"))
  let (env, msgs) ← processHeader header opts msgs ctx (mainModule := moduleName)
  checkMessages msgs
  let action : Frontend.FrontendM (Array Json) := do
    let mut result := #[]
    repeat
      let ns := (← Frontend.getCommandState).scopes.head!.currNamespace
      let done ← Frontend.processCommand
      checkMessages (← Frontend.getCommandState).messages
      if done then break
      let cmd := (← get).commands.back!
      for s in collectDecls cmd do
        let entry ← Frontend.runCommandElabM <| Command.liftTermElabM <| withLCtx {} #[] <| renderDecl ctx ns s
        if let some entry := entry then result := result.push entry
      -- The frontend's history is unnecessary once a command has been rendered.
      modify fun st => { st with commands := #[] }
    return result
  let state := { Command.mkState env msgs opts with infoState := { enabled := false } }
  let (decls, _) ← (action.run {inputCtx := ctx}).run
    {parserState := ps, commandState := state, cmdPos := 0}
  return Json.mkObj [("file", toJson file.toString), ("declarations", toJson decls)]

end LeanReadable

unsafe def main (args : List String) : IO Unit := do
  let [dest, file] := args | throw <| IO.userError "expected output path and one Lean source"
  initSearchPath (← findSysroot)
  enableInitializersExecution
  IO.FS.writeFile dest (← LeanReadable.renderFile ⟨file⟩).compress
