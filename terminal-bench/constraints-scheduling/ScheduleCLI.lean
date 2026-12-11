import Scheduling.NativeIR
import Std.Time

open Scheduling System

private structure Options where
  roster : Option FilePath := none
  native : Option FilePath := none
  output : FilePath := "/app/meeting_scheduled.ics"

private def options : List String → Options → Except String Options
  | [], o => .ok o
  | "--roster" :: file :: rest, o => options rest {o with roster := some file}
  | "--output" :: file :: rest, o => options rest {o with output := file}
  | "--native" :: file :: rest, o => options rest {o with native := some file}
  | _, _ => .error "usage: schedule [--roster FILE] [--output FILE] [--native EXECUTABLE]"

private def requireOK {α} : Except String α → IO α
  | .ok v => pure v
  | .error e => throw (IO.userError e)

private def randomId : IO String := do
  let data ← IO.getRandomBytes 16
  return String.join (data.data.toList.map fun b => String.mk
    [Nat.digitChar (b.toNat/16), Nat.digitChar (b.toNat%16)])

/-- POSIX identity includes hard links. Publication replaces a directory entry
atomically using a fresh file in that same directory. -/
private def protectInputs (output : FilePath) (inputs : List FilePath) : IO Unit := do
  if ← output.pathExists then
    for input in inputs do
      let result ← IO.Process.output {cmd := "test", args := #[output.toString,"-ef",input.toString]}
      match result.exitCode with
      | 0 => throw (IO.userError s!"output aliases an input file: {input}")
      | 1 => pure ()
      | _ => throw (IO.userError s!"could not check file identity: {result.stderr}")

private def publish (output : FilePath) (inputs : List FilePath) (bs : ByteArray) : IO Unit := do
  let tmp := output.withFileName (".schedule-" ++ (← randomId) ++ ".tmp")
  let handle ← IO.FS.Handle.mk tmp .writeNew
  try
    handle.write bs
    handle.flush
    protectInputs output inputs
    IO.FS.rename tmp output
  finally
    if ← tmp.pathExists then IO.FS.removeFile tmp

private def runNative (executable : FilePath) (q : Request) (calendars : List ByteArray)
    (env : Envelope) : IO (Option ByteArray) := do
  let work ← IO.FS.createTempDir
  try
    let input := work / "input"
    let output := work / "output"
    IO.FS.writeFile input (← requireOK (NativeIR.inputs q calendars env))
    let process ← IO.Process.output {cmd := executable.toString, args := #[input.toString, output.toString]}
    match process.exitCode with
    | 0 => some <$> IO.FS.readBinFile output
    | 2 => pure none
    | _ => throw (IO.userError (process.stdout ++ process.stderr).trim)
  finally
    IO.FS.removeDirAll work

private def execute (opts : Options) : IO UInt32 := do
  let text ← match opts.roster with
    | some p => IO.FS.readFile p
    | none => pure (include_str "benchmark.json")
  let json ← requireOK (Lean.Json.parse text)
  let roster : Roster ← requireOK (Lean.fromJson? json)
  let q ← requireOK roster.request
  let dir := (opts.roster.bind FilePath.parent).getD "."
  let paths := roster.attendees.map (fun p => dir / p.calendar)
  let inputs := opts.roster.toList ++ paths
  protectInputs opts.output inputs
  let calendars ← paths.mapM IO.FS.readBinFile
  let now ← Std.Time.Timestamp.now
  let stamp := (now.toSecondsSinceUnixEpoch.val + 719162 * 86400).toNat
  let env : Envelope := ⟨roster.title,roster.organizer,(← randomId) ++ "@cjrminus",stamp⟩
  let result ← match opts.native with
    | some executable => runNative executable q calendars env
    | none => requireOK (scheduleBytes q calendars env)
  match result with
  | none => IO.eprintln "No feasible meeting slot."; return 2
  | some bytes => publish opts.output inputs bytes; IO.println opts.output; return 0

def main (args : List String) : IO UInt32 := do
  if args == ["--help"] then
    IO.println "schedule [--roster FILE] [--output FILE] [--native EXECUTABLE]"
    return 0
  try
    execute (← requireOK (options args {}))
  catch e =>
    IO.eprintln e
    return (1 : UInt32)
