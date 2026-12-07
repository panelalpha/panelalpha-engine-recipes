"""Gives the admin account the engine's generated login.

ThreatAtlas closes public registration (POST /api/auth/register answers 403) and
creates its first account in an Alembic migration, with a password published in
docs/installation.md: admin@acme.com / Admin@1234. Every install therefore
answers that login to anyone. This script runs after `alembic upgrade head` in a
container with no published port and hands that same account the e-mail and the
password from ~/.panelalpha/app-credentials.env instead.

Repeatable, and it never overwrites an account it did not create:
  - the generated e-mail already has a user (a redeploy) -> nothing to do;
  - any other admin exists (the owner renamed or replaced the account) -> left alone;
  - otherwise the migration's admin@acme.com is renamed and re-hashed;
  - an install with neither (a schema from another fork) gets an admin created.
"""

import os
import sys

from sqlalchemy import or_

from app.auth.password import get_password_hash
from app.database import SessionLocal
from app.models import User

# The account the migration inserts, with the password its docs publish.
STOCK_EMAIL = "admin@acme.com"

email = (os.environ.get("THREATATLAS_ADMIN_EMAIL") or "").strip()
password = os.environ.get("THREATATLAS_ADMIN_PASSWORD") or ""
if not email or not password:
    print(
        "threatatlas: THREATATLAS_ADMIN_EMAIL and THREATATLAS_ADMIN_PASSWORD are required",
        file=sys.stderr,
    )
    sys.exit(1)

db = SessionLocal()
try:
    if db.query(User).filter(User.email == email).first() is not None:
        print(f"threatatlas: {email} already exists; left as it is", file=sys.stderr)
        sys.exit(0)

    others = [
        user
        for user in db.query(User)
        .filter(or_(User.is_superuser.is_(True), User.role == "admin"))
        .all()
        if (user.email or "").lower() != STOCK_EMAIL
    ]
    if others:
        print(
            f"threatatlas: an admin ({others[0].email}) already exists; left as it is",
            file=sys.stderr,
        )
        sys.exit(0)

    stock = db.query(User).filter(User.email == STOCK_EMAIL).first()
    if stock is not None:
        stock.email = email
        stock.hashed_password = get_password_hash(password)
        stock.role = "admin"
        stock.is_superuser = True
        stock.is_active = True
        db.commit()
        print(
            f"threatatlas: renamed the migration's {STOCK_EMAIL} to {email} with the generated password",
            file=sys.stderr,
        )
        sys.exit(0)

    username = "admin"
    if db.query(User).filter(User.username == username).first() is not None:
        username = email.split("@")[0][:100]
    db.add(
        User(
            email=email,
            username=username,
            hashed_password=get_password_hash(password),
            full_name="Admin",
            is_active=True,
            is_superuser=True,
            role="admin",
        )
    )
    db.commit()
    print(f"threatatlas: created admin {email}", file=sys.stderr)
finally:
    db.close()
