from concurrent.futures import ThreadPoolExecutor
from threading import Lock

import grpc
import kv_store_pb2 as messages
import kv_store_pb2_grpc as service


class Server(service.KVStoreServicer):
    def __init__(self):
        self._values: dict[str, int] = {}
        self._lock = Lock()

    def GetVal(self, request, context):
        with self._lock:
            value = self._values.get(request.key, 0)
        return messages.GetValResponse(val=value)

    def SetVal(self, request, context):
        with self._lock:
            self._values[request.key] = request.value
        return messages.SetValResponse(val=request.value)


if __name__ == "__main__":
    server = grpc.server(ThreadPoolExecutor(max_workers=4))
    service.add_KVStoreServicer_to_server(Server(), server)
    if server.add_insecure_port("127.0.0.1:@PORT@") != @PORT@:
        raise RuntimeError("Could not bind the KVStore endpoint")
    server.start()
    server.wait_for_termination()
