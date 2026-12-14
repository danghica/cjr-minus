import Cjr.Cangjie.ByteArtifact

namespace NginxLogging
open Cjr Cjr.Cangjie.ByteArtifact

def port := 8080
def root := "/var/www/html"
def accessLog := "/var/log/nginx/benchmark-access.log"
def errorLog := "/var/log/nginx/benchmark-error.log"
def zoneName := "benchmark_per_ip"
def rate := 10
def burst := 10
def zoneMB := 10
def sitePath := "/etc/nginx/conf.d/benchmark-site.conf"
def defaultSite := "/etc/nginx/sites-enabled/default"

def fields := ["[$time_local]", "$request_method", "$request_uri", "$status", "\"$http_user_agent\""]
def logDirective := "log_format benchmark '" ++ String.intercalate " " fields ++ "';"
def rateDirective := s!"limit_req_zone $binary_remote_addr zone={zoneName}:{zoneMB}m rate={rate}r/s;"
def burstDirective := s!"limit_req zone={zoneName} burst={burst} nodelay;"

theorem log_fields : logDirective =
    "log_format benchmark '[$time_local] $request_method $request_uri $status \"$http_user_agent\"';" := by decide

theorem rate_and_burst : rateDirective = "limit_req_zone $binary_remote_addr zone=benchmark_per_ip:10m rate=10r/s;" ∧
    burstDirective = "limit_req zone=benchmark_per_ip burst=10 nodelay;" := by decide

def page := "Welcome to the benchmark webserver"
def missing := "Page not found - Please check your URL"
def files := [(root ++ "/index.html", page), (root ++ "/404.html", missing)]

theorem pages : files = [("/var/www/html/index.html", "Welcome to the benchmark webserver"),
    ("/var/www/html/404.html", "Page not found - Please check your URL")] := by decide

def conf := "user www-data;\nworker_processes 1;\npid /run/nginx.pid;\nevents { worker_connections 512; }\n" ++
  "http {\n    include /etc/nginx/mime.types;\n    default_type application/octet-stream;\n    " ++
  logDirective ++ "\n    " ++ rateDirective ++ "\n    include /etc/nginx/conf.d/*.conf;\n}\n"

def siteDirectives : List String :=
  [s!"listen {port};", s!"root {root};", "index index.html;", s!"access_log {accessLog} benchmark;",
    s!"error_log {errorLog};", burstDirective, "limit_req_status 429;", "error_page 404 /404.html;",
    "location = /404.html { internal; }", "location / { try_files $uri $uri/ =404; }"]

theorem server_directives :
    ["listen 8080;", "root /var/www/html;", "access_log /var/log/nginx/benchmark-access.log benchmark;",
      "error_log /var/log/nginx/benchmark-error.log;", "error_page 404 /404.html;"].all
        (siteDirectives.contains ·) = true := by decide

def writeFile (path text : String) := s!"cat > {path} <<'BENCHMARK_FILE'\n{text}\nBENCHMARK_FILE\n"
def checkAndStart :=
  ["nginx -t", "if [ -s /run/nginx.pid ]; then nginx -s reload; else nginx; fi",
   s!"curl --fail --silent --show-error --retry 5 --retry-connrefused http://127.0.0.1:{port}/ >/dev/null",
   "printf '%s\\n' '" ++ accessLog ++ "'"]

theorem checks_before_start : checkAndStart.take 2 =
    ["nginx -t", "if [ -s /run/nginx.pid ]; then nginx -s reload; else nginx; fi"] := rfl

/-- Nginx and the shell implement execution of the serialized directives and
commands. The native verifier observes their effect in an isolated container. -/
def script := "#!/bin/sh\nset -eu\napt-get update\n" ++
  "DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends nginx\n" ++
  s!"mkdir -p {root}\nrm -f {defaultSite}\n" ++ writeFile "/etc/nginx/nginx.conf" conf ++
  writeFile sitePath ("server {\n    " ++ String.intercalate "\n    " siteDirectives ++ "\n}") ++
  String.join (files.map fun (path, text) => writeFile path text) ++
  String.intercalate "\n" checkAndStart ++ "\n"

def bytes := script.toUTF8.data.toList

theorem emitted_nginx_configuration (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end NginxLogging
