# Taglish setup handoff (for Claude on the owner's computers)

Goal: run `server/` on the owner's Ubuntu mini PC (`server--NS`), reachable at
`https://taglish.playspades.online` through a Cloudflare Tunnel, then connect the
iPhone app to it.

**Never print secrets** (the OpenAI key, `APP_TOKEN`, tunnel tokens) or put them
in git or chat. Use variables and pipes, and do not read `.env` files aloud.

## Part 1: on the mini PC

Already done: this branch is cloned to `~/taglish`, `~/taglish/server/.env` holds
a working `OPENAI_API_KEY`, and Docker works.

Leave these alone: every other container and service, every existing Cloudflare
tunnel and DNS record, and the live site at www.playspades.online.
`taglish-translation-1` (`/srv/taglish`, port 8765) is an older text-only backend
that can keep running next to this one.

1. **Cloudflare account.** In Chrome, open https://dash.cloudflare.com. The right
   account shows `playspades.online` as **Active**. In `hello@claybirdlabs.com` it
   shows as "Moved", so that one is wrong. The owner does all logins.
2. **Tunnel.** In that account: Networking > Tunnels > Create a tunnel, named
   `taglish`, environment Docker. Do not run the command Cloudflare shows.
3. **Start the server.** `server/setup.sh` asks for the OpenAI key (an empty line
   keeps the saved one) and then the tunnel command. Use the page's copy button and
   pipe the clipboard in, so the token is never shown:
   `{ echo; wl-paste; } | bash ~/taglish/server/setup.sh` (or `xclip -o -selection
   clipboard`). If that is not possible, ask the owner to run the script in their own
   terminal and paste the command there. `curl http://127.0.0.1:8787/health` should
   return `{"ok":true}`.
4. **Route.** In the same tunnel: Routes > Add route > Published application,
   subdomain `taglish`, domain `playspades.online`, service URL
   `http://taglish:8787`. Show the owner these values before saving.
5. **Check.** `https://taglish.playspades.online/health` returns `{"ok":true}` and
   https://www.playspades.online still loads.
6. **Clean up, after asking the owner.** The container `nifty_wiles` is a stray
   `cloudflared` for a `taglish` tunnel in the wrong account. It can be stopped.

## Part 2: on the Mac

1. Ask the owner which Taglish app they use. This repository has an older iPhone
   app. There may be a newer iPhone and Apple Watch project on the Mac with a
   "Backend Settings" screen; it still uses Apple's speech recognition and is not in
   GitHub. If that is the one in use, stop and agree a plan before changing it.
2. For the app in this repository: copy `ServerConfig.example.plist` to
   `KwentoLink/ServerConfig.plist` (ignored by git), set `ServerURL` to
   `https://taglish.playspades.online` and `AppToken` to `APP_TOKEN` from
   `~/taglish/server/.env` on the mini PC, moved over SSH without printing it.
3. Build the `KwentoLink` project with `xcodebuild` and fix any compile errors; it
   has never been built in Xcode. The owner picks their team under Signing &
   Capabilities and runs it on their iPhone.
