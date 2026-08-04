const {onSchedule} = require("firebase-functions/v2/scheduler");
const {onDocumentDeleted} = require("firebase-functions/v2/firestore");
const admin = require("firebase-admin");
admin.initializeApp();

// ── scheduled cleanup: delete rooms with stale heartbeat ──
exports.cleanupStaleRooms = onSchedule(
    {
      schedule: "every 2 minutes",
      timeoutSeconds: 300,
      memory: "256MiB",
      region: "us-central1",
    },
    async (event) => {
      const firestore = admin.firestore();
      const now = admin.firestore.Timestamp.now();
      const staleThreshold = 60; // seconds

      const snapshot = await firestore
          .collection("live_rooms")
          .where("status", "==", "live")
          .get();

      if (snapshot.empty) {
        console.log("No live rooms to check.");
        return;
      }

      const deletePromises = [];
      snapshot.forEach((doc) => {
        const data = doc.data();
        const heartbeat = data.lastHeartbeat;
        if (!heartbeat) {
          deletePromises.push(doc.ref.delete());
          return;
        }

        const diffSeconds =
                (now.toDate().getTime() - heartbeat.toDate().getTime()) / 1000;
        if (diffSeconds > staleThreshold) {
          deletePromises.push(doc.ref.delete());
          console.log(
              `Deleting stale room: ${doc.id}, ` +
                    `last heartbeat ${diffSeconds}s ago`,
          );
        }
      });

      await Promise.all(deletePromises);
      console.log(`Deleted ${deletePromises.length} stale rooms.`);
    },
);

// ── onDelete: clean up broadcasts and signals subcollections ──
exports.cleanupRoomSubcollections = onDocumentDeleted(
    "live_rooms/{roomId}",
    async (event) => {
      const roomId = event.params.roomId;
      const firestore = admin.firestore();

      /**
           * Deletes all documents from a collection using batched writes.
           * @param {FirebaseFirestore.CollectionReference} collectionRef
           * @param {number} batchSize
           * @return {Promise<number>} number of deleted documents
           */
      async function deleteCollection(collectionRef, batchSize = 200) {
        let deleted = 0;
        let hasMore = true;

        while (hasMore) {
          const query = collectionRef.limit(batchSize);
          const snapshot = await query.get();
          if (snapshot.empty) {
            hasMore = false;
            break;
          }

          const batch = firestore.batch();
          snapshot.docs.forEach((doc) => {
            batch.delete(doc.ref);
          });
          await batch.commit();
          deleted += snapshot.docs.length;
          console.log(`Deleted ${deleted} docs from ${collectionRef.path}`);
          if (snapshot.docs.length < batchSize) {
            hasMore = false;
          }
        }
        return deleted;
      }

      const broadcastsRef = firestore
          .collection("live_rooms")
          .doc(roomId)
          .collection("broadcasts");
      const signalsRef = firestore
          .collection("live_rooms")
          .doc(roomId)
          .collection("signals");

      await Promise.all([
        deleteCollection(broadcastsRef),
        deleteCollection(signalsRef),
      ]);

      console.log(
          `Cleanup for room ${roomId}: broadcasts and signals removed.`,
      );
    },
);
