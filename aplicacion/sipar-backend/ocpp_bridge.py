import asyncio
import websockets

RENDER_BASE = "wss://sipar-5cr6.onrender.com/api/v1/ocpp/"
DEFAULT_CHARGER_ID = "PY015IPALE"
LISTEN_HOST = "0.0.0.0"
LISTEN_PORT = 8080  # Sin permisos de sudo; en un VPS puedes usar 80


async def pipe(source, dest, label):
    try:
        async for message in source:
            print(f"[{label}] {message}")
            await dest.send(message)
    except websockets.ConnectionClosed as e:
        print(f"[{label}] Conexión cerrada: code={e.code} reason={e.reason}")


async def handler(client_ws):
    path = client_ws.request.path
    subprotocol = client_ws.subprotocol
    remote = client_ws.remote_address
    print(f"\n🔌 Conexión entrante desde {remote} | path='{path}' | subprotocol='{subprotocol}'")

    # Extrae el serial del path si el cargador lo envía; si no, usa PY015IPALE
    clean_path = path.rstrip("/")
    charger_id = clean_path.split("/")[-1] if "/" in clean_path else ""
    if not charger_id or charger_id.lower() in ("ocpp", "v1", "api"):
        charger_id = DEFAULT_CHARGER_ID

    target_url = f"{RENDER_BASE}{charger_id}"
    print(f"➡️  Reenviando hacia: {target_url}")

    try:
        async with websockets.connect(
            target_url,
            subprotocols=["ocpp1.6"],
            ping_interval=None,  # OCPP maneja sus propios Heartbeats
        ) as render_ws:
            print(f"✅ Túnel abierto con Render para {charger_id}")
            t1 = asyncio.create_task(pipe(client_ws, render_ws, f"CARGADOR -> RENDER"))
            t2 = asyncio.create_task(pipe(render_ws, client_ws, f"RENDER -> CARGADOR"))
            done, pending = await asyncio.wait({t1, t2}, return_when=asyncio.FIRST_COMPLETED)
            for task in pending:
                task.cancel()
    except Exception as e:
        print(f"❌ Error conectando a Render: {e}")


async def main():
    print(f"🚀 Puente OCPP ws:// escuchando en ws://{LISTEN_HOST}:{LISTEN_PORT}/")
    async with websockets.serve(
        handler,
        LISTEN_HOST,
        LISTEN_PORT,
        ping_interval=None,
    ):
        await asyncio.Future()



if __name__ == "__main__":
    asyncio.run(main())
