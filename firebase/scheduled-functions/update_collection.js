const { nextEventDate, nextMonthlyDate } = require("./rollover");

/**
 * Moves every past date in `field` of the monthly documents in `collection` to
 * its next month. Events follow the day rules of nextEventDate. One faulty document does not stop the others, but the run
 * still ends in an error so that it shows up in the log.
 */
async function updateCollection({ db, collection, field, now, toTimestamp }) {
  const snapshot = await db
    .collection(collection)
    .where("repeatsMonthly", "==", true)
    .get();

  let updated = 0;
  const failed = [];
  for (const doc of snapshot.docs) {
    try {
      const data = doc.data();
      const date = data[field].toDate();
      const next =
        collection === "Events"
          ? nextEventDate(data.name, date, now)
          : nextMonthlyDate(date, now);
      if (next) {
        await doc.ref.update({ [field]: toTimestamp(next) });
        updated++;
      }
    } catch (error) {
      failed.push(`${doc.id}: ${error.message}`);
    }
  }

  console.log(
    `${collection}: ${snapshot.docs.length} checked, ${updated} moved, ` +
      `${failed.length} failed`,
  );
  if (failed.length > 0) {
    throw new Error(`${collection} not updated: ${failed.join("; ")}`);
  }
}

module.exports = { updateCollection };
