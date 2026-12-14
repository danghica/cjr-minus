import Cjr.Cangjie.ByteArtifact

namespace OpenSSLCert
open Cjr Cjr.Cangjie.ByteArtifact

structure Config where
  bits : Nat
  days : Nat
  org : String
  commonName : String

def config : Config := ⟨2048, 365, "DevOps Team", "dev-internal.company.local"⟩

def directory := "/app/ssl"
def key := directory ++ "/server.key"
def cert := directory ++ "/server.crt"
def combined := directory ++ "/server.pem"
def verification := directory ++ "/verification.txt"
def checkScriptPath := "/app/check_cert.py"

def subject (c : Config) := s!"/O={c.org}/CN={c.commonName}"
def requestArgs (c : Config) : List String :=
  ["req", "-new", "-x509", "-newkey", s!"rsa:{c.bits}", "-nodes", "-sha256", "-days",
    toString c.days, "-subj", subject c, "-keyout", key, "-out", cert]

theorem requested_key_and_certificate : requestArgs config =
    ["req", "-new", "-x509", "-newkey", "rsa:2048", "-nodes", "-sha256", "-days", "365",
      "-subj", "/O=DevOps Team/CN=dev-internal.company.local", "-keyout", "/app/ssl/server.key",
      "-out", "/app/ssl/server.crt"] := by decide

def permissionArgs := ["600", key, combined]
def verificationArgs := ["x509", "-in", cert, "-noout", "-subject", "-dates", "-fingerprint", "-sha256"]

theorem private_permissions : permissionArgs = ["600", "/app/ssl/server.key", "/app/ssl/server.pem"] := rfl
theorem verification_fields : verificationArgs =
    ["x509", "-in", "/app/ssl/server.crt", "-noout", "-subject", "-dates", "-fingerprint", "-sha256"] := rfl

def checker := include_str "checker.py.inc"
def shellArgs (args : List String) := String.intercalate " " (args.map fun arg => "'" ++ arg ++ "'")

/-- The OS provides the stated shell and filesystem operations. OpenSSL
implements key generation, self-signing, dates and fingerprint calculation. -/
def instructions := String.join
  ["#!/bin/sh\nset -eu\numask 077\nmkdir -p ", directory, "\nopenssl ", shellArgs (requestArgs config), "\ncat ",
   key, " ", cert, " > ", combined, "\nchmod ", shellArgs permissionArgs, "\nopenssl ",
   shellArgs verificationArgs, " > ", verification, "\ncat > ", checkScriptPath, " <<'PY'\n", checker, "\nPY\n"]

def sourceBytes := instructions.toUTF8.data.toList

theorem emitted_certificate_workflow (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction sourceBytes).body)) (int pos)) s
      (.lit (.int ((sourceBytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct sourceBytes pos s

end OpenSSLCert
