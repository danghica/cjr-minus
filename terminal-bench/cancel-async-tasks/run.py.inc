import asyncio
from collections.abc import Awaitable, Callable


async def run_tasks(tasks: list[Callable[[], Awaitable[None]]], max_concurrent: int) -> None:
    """Run at most max_concurrent jobs and wait for worker cleanup on cancellation."""
    if max_concurrent <= 0:
        raise ValueError("max_concurrent must be positive")

    pending = iter(tasks)

    async def worker() -> None:
        current = asyncio.current_task()
        while current is not None and not current.cancelling():
            job = next(pending, None)
            if job is None:
                return
            await job()

    async with asyncio.TaskGroup() as group:
        for _ in range(min(len(tasks), max_concurrent)):
            group.create_task(worker())
