
import getpass

from app.db.session import SessionLocal
from app.models.user import User, UserRole
from app.core.security import hash_password


EMAIL = "wholesaler@example.com"
FULL_NAME = "Test Wholesaler"


def main():
    db = SessionLocal()

    try:
        existing = db.query(User).filter(
            User.email == EMAIL
        ).first()

        if existing:
            print("Account already exists.")
            print("Email:", existing.email)
            print("Role:", existing.role.name)
            return

        password = getpass.getpass("Enter Wholesaler password: ")
        confirm = getpass.getpass("Confirm password: ")

        if password != confirm:
            print("Passwords do not match.")
            return

        if len(password.encode("utf-8")) < 8:
            print("Password must contain at least 8 bytes.")
            return

        user = User(
            full_name=FULL_NAME,
            email=EMAIL,
            password_hash=hash_password(password),
            role=UserRole.WHOLESALER,
            preferred_language="fr",
            is_active=True,
        )

        db.add(user)
        db.commit()
        db.refresh(user)

        print("WHOLESALER CREATED SUCCESSFULLY")
        print("ID:", user.id)
        print("Email:", user.email)
        print("Role:", user.role.name)

    except Exception:
        db.rollback()
        raise
    finally:
        db.close()


if __name__ == "__main__":
    main()
