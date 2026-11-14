import base64
import binascii
import json
import logging
import firebase_admin
from firebase_admin import credentials

from app.core.config import settings

logger = logging.getLogger(__name__)


def initialize_firebase() -> None:
    try:
        firebase_admin.get_app()
        return
    except ValueError:
        pass

    encoded_key = settings.firebase_service_account_json_base64

    logger.info(
        "Firebase service account env loaded: %s",
        bool(encoded_key),
    )

    if not encoded_key:
        logger.warning("Firebase Admin is not configured.")
        return

    try:
        decoded_json = base64.b64decode(
            encoded_key,
            validate=True,
        ).decode("utf-8")

        service_account = json.loads(decoded_json)

        credential = credentials.Certificate(service_account)

        firebase_admin.initialize_app(
            credential,
            {
                "projectId": settings.firebase_project_id,
            },
        )

        logger.info("Firebase Admin initialized successfully.")

    except (
        ValueError,
        TypeError,
        KeyError,
        binascii.Error,
        UnicodeDecodeError,
    ):
        logger.exception("Invalid Firebase service account configuration.")
        raise