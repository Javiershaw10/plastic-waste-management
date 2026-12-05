from collections.abc import AsyncGenerator, Callable
from contextlib import asynccontextmanager

from fastapi import FastAPI

from app.api.routes import router
from app.services.predictor import PredictorProtocol, load_predictor


def create_app(
    predictor_factory: Callable[[], PredictorProtocol] = load_predictor,
) -> FastAPI:
    @asynccontextmanager
    async def lifespan(application: FastAPI) -> AsyncGenerator[None, None]:
        application.state.predictor = predictor_factory()
        yield
        del application.state.predictor

    application = FastAPI(
        title="Plastik Scan API",
        version="0.1.0",
        lifespan=lifespan,
    )
    application.include_router(router)
    return application


app = create_app()
