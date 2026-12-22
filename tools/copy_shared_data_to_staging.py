"""Copies Clero's shared, public data from the live database to staging.

Run it in Google Cloud Shell, signed in to the account that owns both projects:

    pip install --quiet google-cloud-firestore
    python3 copy_shared_data_to_staging.py

It only reads from the live project. It copies the three collections below and
nothing else, so no users, flight entries or other personal data leave the live
database. Running it again overwrites the same documents in staging.
"""

from google.cloud import firestore

LIVE = "clero-nw3vi7"
STAGING = "clero-staging-d1f0d"
SHARED_COLLECTIONS = ("deadlines", "Events", "flight_durations")


def copy(source, target):
    for name in SHARED_COLLECTIONS:
        batch = target.batch()
        count = 0
        for document in source.collection(name).stream():
            batch.set(target.collection(name).document(document.id), document.to_dict())
            count += 1
            if count % 400 == 0:
                batch.commit()
                batch = target.batch()
        batch.commit()
        print(f"{name}: {count} documents copied")


if __name__ == "__main__":
    copy(firestore.Client(project=LIVE), firestore.Client(project=STAGING))
