# Taglish

iPhone app that records speech and translates between
English and Tagalog, Cebuano or Ilocano.
The app sends each recording to a small server (`server/`), which uses OpenAI
for both speech-to-text and translation. The OpenAI key lives only on the server.

## 1. Run the server

```sh
cd server
cp .env.example .env      # fill in OPENAI_API_KEY and APP_TOKEN
docker compose up -d --build
curl http://127.0.0.1:8787/health
```

iPhones require HTTPS. Either point your existing reverse proxy at
`127.0.0.1:8787`, or set `DOMAIN` in `.env` and run
`docker compose --profile https up -d --build` (needs ports 80 and 443 free).
For a server at home, a Cloudflare Tunnel avoids opening router ports: create a
tunnel in Cloudflare, point its public hostname at `http://taglish:8787`, set
`TUNNEL_TOKEN` in `.env` and run `docker compose --profile tunnel up -d --build`.
`./setup.sh` asks for the secrets and does all of this except the Cloudflare route.
If your reverse proxy is itself a container, put both on the same Docker
network and point it at `taglish:8787`.

After changing `.env`, run `docker compose up -d` again to apply it.

## 2. Point the app at it

```sh
cp ServerConfig.example.plist KwentoLink/ServerConfig.plist
```

Fill in the server address and the same `APP_TOKEN`, then build in Xcode.
`ServerConfig.plist` and `.env` are ignored by git; keep it that way, since this
repository is public.
