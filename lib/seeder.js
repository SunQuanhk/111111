// seeder.js
const admin = require('firebase-admin');
const faker = require('faker');

// Initialize admin SDK
admin.initializeApp({
  credential: admin.credential.cert('./serviceAccountKey.json')
});

const db = admin.firestore();
const auth = admin.auth();

async function createMockData() {
  console.log('Creating mock users...');
  
  // Create 10 mock users
  const users = [];
  for (let i = 0; i < 10; i++) {
    const email = faker.internet.email();
    const user = await auth.createUser({
      email: email,
      password: 'password123',
      displayName: faker.name.findName(),
      photoURL: faker.image.avatar()
    });
    
    await db.collection('users').doc(user.uid).set({
      displayName: user.displayName,
      photoURL: user.photoURL,
      stars: faker.datatype.number({ min: 0, max: 100 }),
      bio: faker.lorem.sentence(),
      createdAt: admin.firestore.FieldValue.serverTimestamp()
    });
    
    users.push(user);
    console.log(`Created user: ${user.email}`);
  }
  
  console.log('Creating mock communities...');
  
  // Create 20 mock communities
  const communities = [];
  for (let i = 0; i < 20; i++) {
    const author = users[Math.floor(Math.random() * users.length)];
    const communityRef = await db.collection('communities').add({
      title: faker.company.companyName() + ' Community',
      authorId: author.uid,
      headImageUrl: `https://picsum.photos/seed/${i}/400/200`,
      members: faker.datatype.number({ min: 10, max: 1000 }),
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      isActive: true
    });
    
    // Set author as owner
    await db.collection('communities').doc(communityRef.id)
      .collection('roles').doc(author.uid).set({
        role: 'owner'
      });
    
    communities.push({ id: communityRef.id, authorId: author.uid });
    console.log(`Created community: ${communityRef.id}`);
    
    // Create 5-10 posts per community
    const postCount = faker.datatype.number({ min: 5, max: 10 });
    for (let j = 0; j < postCount; j++) {
      const postAuthor = users[Math.floor(Math.random() * users.length)];
      const postRef = await db.collection('communities').doc(communityRef.id)
        .collection('posts').add({
          authorId: postAuthor.uid,
          text: faker.lorem.paragraph(),
          images: Math.random() > 0.7 ? [`https://picsum.photos/seed/${i}${j}/600/400`] : [],
          likes: faker.datatype.number({ min: 0, max: 50 }),
          comments: faker.datatype.number({ min: 0, max: 20 }),
          createdAt: admin.firestore.FieldValue.serverTimestamp()
        });
      
      // Create 0-5 comments per post
      const commentCount = faker.datatype.number({ min: 0, max: 5 });
      for (let k = 0; k < commentCount; k++) {
        const commentAuthor = users[Math.floor(Math.random() * users.length)];
        await db.collection('communities').doc(communityRef.id)
          .collection('posts').doc(postRef.id)
          .collection('comments').add({
            authorId: commentAuthor.uid,
            text: faker.lorem.sentence(),
            createdAt: admin.firestore.FieldValue.serverTimestamp()
          });
      }
    }
  }
  
  console.log('Mock data created successfully!');
  console.log('\nTest accounts:');
  users.slice(0, 3).forEach(user => {
    console.log(`Email: ${user.email}, Password: password123`);
  });
}

createMockData().catch(console.error);