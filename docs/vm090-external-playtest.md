# VM-0.9.0 — External Playtest Candidate

Parent: `review/vm-0.8.6-arcade-difficulty` at `10e07fc`. Candidate:
`release-candidate/vm-0.9.0-external-playtest`. Founder acceptance is
provisional: Escalating Standard made the clear feel earned and Accelerated
Overload delivered the intended challenge. The current audiovisual layer does
not yet convey enough chaos to the founder. Work investigates that separately;
these are not broader retention findings.

- Standard uses VM-0.8.6 B: **0/5/10/15/25/40s**, normal Refund score,
  chute-based coin opening and **CLOCKED OUT.** at **60.0 active seconds**.
- Overload uses VM-0.8.6 C: **UNSTABLE 0s, CRITICAL 5s, CATASTROPHIC 10s,
  MAX 20s**, endless. No WARNING or SEVERE and no new MAX tuning.
- Existing warning durations (0.20s electrical, 0.45s ordinary, 1.10s
  rack), collision, scheduling and safety constraints are unchanged. The
  approximately five-second opening remains a playtest question.
- Single Jump, Arcade Punch B, existing C2 visuals and audio are retained.
  Takeoff is enabled provisionally; perceptual benefit unconfirmed. Both
  landings, Double Jump, authored encounters and review controls are excluded.
- The candidate reads/writes `user://vm090_standard_best.cfg` and
  `user://vm090_overload_best.cfg`, with no migration or deletion of old
  records. Standard keeps its highest Refund total on a finished run;
  Overload uses `floor(100 × active seconds) + 250 × Refunds`.
- Mode Select explains movement, jump, leftward belt drift, OUT and Refunds.
  The normal Retry button remains on results; results identify the mode,
  run duration, Refund total, outcome/cause and Overload Score.

## Validation

13 focused assertions and all 61 regression scripts passed, running older
audio timing tests at normal speed. The fixture verified exact completion,
real pickups, both record paths, Pause/Retry, and reloading both records in
a fresh session. Real Chrome play earned Standard 1 and Overload 2,653
(24.03s, one Refund); independent IndexedDB entries and both displayed
best values survived reload. AudioContext advanced after real clicks and
taps. Chrome rendered desktop (including Overload at 21.73s), 640×360
touch deck and 844×390 side wings. Tested combined touch move/jump,
Pause/Retry and rotation. The WebGL buffer warnings seen in VM-0.8.6
persisted in Chrome, including desktop; sampled frames and gameplay did not
show missing HUD or hazards. Warnings are not proof of a visible failure or
guaranteed harmlessness across engines. No physical phone acceptance.

## Build and private phone test

Mac: `http://127.0.0.1:8190/index.html`. To restart local hosting from
the project root:

```sh
python3 -m http.server 8190 --bind 127.0.0.1 --directory builds/VM-0.9.0-EXTERNAL-PLAYTEST
```

The local archive is `builds/VM-0.9.0-EXTERNAL-PLAYTEST-web.zip`. Its nine
files pass ZIP integrity and `index.html` is at the root. For a later private
HTML Web upload use the ZIP unmodified and a 1152×648 viewport. Do not
publish without approval.

On a separate iPhone, use the same trusted Wi-Fi as the Mac. The Godot
loader requires a secure context; the Mac's LAN IP is not localhost and
plain HTTP will fail. From the repository root, use the existing
`tools/serve_https.py` with a certificate valid for the Mac's Wi-Fi IP.
If there is no trusted local certificate yet, install mkcert with
`brew install mkcert`, then run:

```sh
LAN_IP="$(ipconfig getifaddr en0)"
printf '%s\n' "$LAN_IP" # If empty, stop and use the Wi-Fi IP from System Settings.
CERT_DIR="$(mktemp -d /tmp/vm090-lan.XXXXXX)"
export CAROOT="$CERT_DIR/ca"
mkdir -p "$CAROOT"
mkcert -cert-file "$CERT_DIR/cert.pem" -key-file "$CERT_DIR/key.pem" "$LAN_IP"
openssl x509 -in "$CAROOT/rootCA.pem" -outform DER -out "$CERT_DIR/VM090-Phone-CA.cer"
open -R "$CERT_DIR/VM090-Phone-CA.cer"
python3 tools/serve_https.py --directory builds/VM-0.9.0-EXTERNAL-PLAYTEST \
  --cert "$CERT_DIR/cert.pem" --key "$CERT_DIR/key.pem" --bind "$LAN_IP" --port 8191
```

AirDrop **only** `VM090-Phone-CA.cer` to your test phone—never either
private key. Install that CA under **Settings → General → VPN & Device
Management** and enable full trust under **Settings → General → About →
Certificate Trust Settings**. In Safari open `https://MAC_WIFI_IP:8191/index.html`
and rotate to landscape. Do not port-forward or expose this service
publicly. Stop it with Ctrl-C and remove the temporary trust profile
afterward. Records are scoped to the browser/origin, so phone, Mac and
later hosted records are separate. Physical-phone steps are not a tested
device pass.

## Manual test protocol

Start with an uncoached Standard run. Note whether the player understands
OUT, jumping, and the first Refund without help; observe whether they retry
before prompting. Then try Overload and capture the result after MAX if
reached. Record mode, survival, Refunds, score, outcome/cause, what the
player saw before death, and voluntary retries. Separate difficulty from
fairness and enjoyment. On a physical landscape phone repeat both modes,
including move+jump, Pause/Retry, audio, and refresh after a finished run.
