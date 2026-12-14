import Cjr.Cangjie.ByteArtifact

namespace GitWebserver
open Cjr Cjr.Cangjie.ByteArtifact

def bareRepo := "/git/server"
def branch := "refs/heads/master"
def publicationDir := "/srv/git-site"
def documentRoot := publicationDir ++ "/current"
def port := 8080

/-- Trees are the snapshot provided by Git for the current master revision. -/
abbrev Tree := List (String × String)
def publish (updated : List String) (master : Option Tree) (previous : Tree) : Tree :=
  if updated.contains branch then master.getD previous else previous

theorem publishes_master (tree previous : Tree) : publish [branch] (some tree) previous = tree := rfl

theorem unrelated_branch_keeps_site (refs : List String) (h : refs.contains branch = false)
    (master : Option Tree) (previous : Tree) : publish refs master previous = previous := by
  unfold publish
  rw [h]
  rfl

def serve (tree : Tree) (path : String) := (tree.find? (fun entry => entry.1 == path)).map Prod.snd

theorem committed_html_is_served (body : String) (remaining previous : Tree) :
    serve (publish [branch] (some (("hello.html", body) :: remaining)) previous) "hello.html" = some body := rfl

def publishHook := (include_str "post-receive.sh.inc").replace "@BRANCH@" branch
  |>.replace "@DOCUMENT_ROOT@" documentRoot |>.replace "@PUBLICATION_DIR@" publicationDir

def site := "server {\n" ++ s!"    listen {port};\n    root {documentRoot};\n" ++
  "    disable_symlinks on from=$document_root;\n    location / { try_files $uri $uri/ =404; }\n}\n"

theorem git_and_http_addresses : bareRepo = "/git/server" ∧ port = 8080 ∧
    documentRoot = "/srv/git-site/current" := by decide

/-- Service boundary: Git delivers post-receive updates and the committed tree;
the Linux filesystem switches the complete snapshot link atomically; Nginx
serves the new document root. Authentication belongs to the caller. -/
def workflow := "#!/bin/sh\nset -eu\napt-get update\n" ++
  "DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends git openssh-server nginx\n" ++
  "id git >/dev/null 2>&1 || useradd -m -s /usr/bin/git-shell git\n" ++
  s!"mkdir -p /git {publicationDir} /run/sshd\n" ++
  s!"install -d -o git -g git {bareRepo}\nchown git:git {publicationDir}\n" ++
  s!"runuser -u git -- git init --bare --initial-branch=master {bareRepo}\n" ++
  s!"cat > {bareRepo}/hooks/post-receive <<'HOOK'\n{publishHook}\nHOOK\n" ++
  s!"chmod 755 {bareRepo}/hooks/post-receive\n" ++
  "rm -f /etc/nginx/sites-enabled/default\n" ++
  s!"cat > /etc/nginx/conf.d/git-site.conf <<'SITE'\n{site}\nSITE\n" ++
  "nginx -t\nif [ -s /run/nginx.pid ]; then nginx -s reload; else nginx; fi\n"

def bytes := workflow.toUTF8.data.toList

theorem emitted_deployment_workflow (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end GitWebserver
