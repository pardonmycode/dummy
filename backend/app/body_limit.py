"""A size limit for request bodies (R2-M6).

Uvicorn and FastAPI accept bodies of any size. The app sends a few
kilobytes at most (a dashboard sync with 500 widgets is about 100 KB), so
anything above MAX_REQUEST_BYTES is answered with 413 before it reaches a
route.

With Content-Length the header decides (the server never reads more than
it says). A body without it (chunked) is read up to the limit first and
then handed on, so at most MAX_REQUEST_BYTES are held in memory.
"""
from starlette.responses import JSONResponse

DETAIL = "Request body too large"


class BodySizeLimit:
    def __init__(self, app, max_bytes: int):
        self.app = app
        self.max_bytes = max_bytes

    async def __call__(self, scope, receive, send):
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return

        length = dict(scope.get("headers") or []).get(b"content-length")
        if length is not None:
            try:
                too_large = int(length) > self.max_bytes
            except ValueError:
                too_large = True
            if too_large:
                await self._refuse(scope, receive, send)
            else:
                await self.app(scope, receive, send)
            return

        # No Content-Length: read the body up to the limit
        messages = []
        received = 0
        while True:
            message = await receive()
            messages.append(message)
            if message["type"] != "http.request":
                break
            received += len(message.get("body", b""))
            if received > self.max_bytes:
                await self._refuse(scope, receive, send)
                return
            if not message.get("more_body", False):
                break

        async def replay():
            if messages:
                return messages.pop(0)
            return await receive()

        await self.app(scope, replay, send)

    @staticmethod
    async def _refuse(scope, receive, send):
        await JSONResponse({"detail": DETAIL}, status_code=413)(scope, receive, send)
