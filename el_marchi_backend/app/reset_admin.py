from getpass import getpass

from app.db.session import SessionLocal
from app.models.user import User
from app.core.security import hash_password, verify_password

db = SessionLocal()

try:
    user = db.query(User).filter(
        User.email == "ahmed@example.com"
    ).first()

    if user is None:
        print("Admin account not found!")
    else:
        print("Account found:", user.email)

        password = getpass("Enter new password: ")

        if len(password) < 8:
            print("Password must contain at least 8 characters.")
        else:
            user.password_hash = hash_password(password)

            db.commit()
            db.refresh(user)

            print(
                "Password verified:",
                verify_password(password, user.password_hash)
            )
            print("Role:", user.role)
            print("Password reset successfully!")

finally:
    db.close()