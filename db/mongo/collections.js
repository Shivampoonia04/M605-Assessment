// ReelDock MongoDB – separate NoSQL store for flexible gear feedback
// Use: mongosh "mongodb://localhost:27018" db/mongo/collections.js

db = db.getSiblingDB('reeldock_mongo');

db.createCollection('gear_notes', {
  validator: {
    $jsonSchema: {
      bsonType: 'object',
      required: ['kitTag', 'campusId', 'stars', 'note', 'createdAt'],
      properties: {
        kitTag: { bsonType: 'string' },
        campusId: { bsonType: 'string' },
        stars: { bsonType: 'int', minimum: 1, maximum: 5 },
        note: { bsonType: 'string' },
        tags: { bsonType: 'array' },
        condition: { bsonType: 'string' },
        createdAt: { bsonType: 'date' }
      }
    }
  }
});

db.createCollection('desk_events', {
  validator: {
    $jsonSchema: {
      bsonType: 'object',
      required: ['eventType', 'message', 'createdAt'],
      properties: {
        eventType: { bsonType: 'string' },
        message: { bsonType: 'string' },
        meta: { bsonType: 'object' },
        createdAt: { bsonType: 'date' }
      }
    }
  }
});

print('collections ready');
printjson(db.getCollectionNames());
