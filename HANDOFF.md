# Taglish server setup (for Claude on the owner's Mac)

Goal: run `server/` in Docker on the owner's home server, reachable at
`https://taglish.playspades.online` through a Cloudflare Tunnel, and point the
iPhone app at it.

**Never print secrets** (the OpenAI key, `APP_TOKEN`, the tunnel token) or put
them in git or chat. Pass them through variables and pipes only.

The repository should be cloned to `~/taglish-app` on the Mac.

1. **Tunnel token.** The owner has copied Cloudflare's tunnel install command to
   the clipboard. Extract the token first, before anything else uses the
   clipboard: `pbpaste | grep -oE 'eyJ[A-Za-z0-9_=-]+' | head -1`. Report only
   whether it was found. If not, ask the owner to copy the command again.
2. **OpenAI key.** It is in `~/Downloads/secret.env`; match
   `sk-[A-Za-z0-9_-]{20,}`. Report only whether it was found.
3. **Server login.** Ask the owner for the SSH login. Check that it works and
   that the server has Docker with Compose. Look at what is already running and
   do not change or stop it, in particular anything serving playspades.online.
4. **App token.** Reuse `APP_TOKEN` if the server already has
   `~/taglish/server/.env`; otherwise generate one with `openssl rand -hex 32`.
5. **Deploy.** Clone or update this branch in `~/taglish` on the server. Write
   `~/taglish/server/.env` (mode 600) with `OPENAI_API_KEY`, `APP_TOKEN` and
   `TUNNEL_TOKEN`, sending it over SSH standard input. Then, in
   `~/taglish/server`, run `docker compose --profile tunnel up -d --build`.
   If port 8787 is taken, change only the host side of the port mapping.
   `curl http://127.0.0.1:8787/health` on the server should return `{"ok":true}`.
6. **Route.** Ask the owner to open the `taglish` tunnel in Cloudflare and choose
   Routes > Add route > Published application: subdomain `taglish`, domain
   `playspades.online`, service URL `http://taglish:8787`. Then check that
   `https://taglish.playspades.online/health` returns `{"ok":true}`.
7. **App.** Copy `ServerConfig.example.plist` to `KwentoLink/ServerConfig.plist`
   (ignored by git). Set `ServerURL` to `https://taglish.playspades.online` and
   `AppToken` to the same `APP_TOKEN`. Build the `KwentoLink` project with
   `xcodebuild` for a simulator and fix any compile errors; it has never been
   built in Xcode. Then ask the owner to choose their team under Signing &
   Capabilities and run it on their iPhone.
8. Once the app translates speech, remind the owner to delete
   `~/Downloads/secret.env`. Do not delete it yourself.
