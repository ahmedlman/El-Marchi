from app.db.session import SessionLocal
from app.models.user import User, UserRole

db = SessionLocal()

try:
    user = (
        db.query(User)
        .filter(User.email == "ahmed@example.com")
        .with_for_update()
        .first()
    )

    if user is None:
        print("ERROR: Ahmed account not found in Neon.")
    else:
        user.role = UserRole.SUPER_ADMIN
        db.commit()
        db.refresh(user)

        print("SUCCESS: Account promoted!")
        print("ID:", user.id)
        print("Name:", user.full_name)
        print("Email:", user.email)
        print("Role:", user.role.value)
        print("Active:", user.is_active)

except Exception as e:
    db.rollback()
    print("ERROR:", str(e))

finally:
    db.close()