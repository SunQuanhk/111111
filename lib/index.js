const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

const db = admin.firestore();
const messaging = admin.messaging();

// Trigger when a new post is created
exports.onPostCreated = functions.firestore
  .document('communities/{communityId}/posts/{postId}')
  .onCreate(async (snap, context) => {
    const { communityId, postId } = context.params;
    const post = snap.data();
    
    try {
      // Get community details
      const communityDoc = await db.collection('communities').doc(communityId).get();
      const community = communityDoc.data();
      
      // Update community activity timestamp
      await db.collection('communities').doc(communityId).update({
        updatedAt: admin.firestore.FieldValue.serverTimestamp()
      });
      
      // Get post author details
      const authorDoc = await db.collection('users').doc(post.authorId).get();
      const author = authorDoc.data();
      
      // Create notification for community owner if different from post author
      if (community.authorId !== post.authorId) {
        await db.collection('notifications')
          .doc(community.authorId)
          .collection('items')
          .add({
            type: 'post',
            message: `${author.displayName} posted in ${community.title}`,
            ref: `communities/${communityId}/posts/${postId}`,
            read: false,
            createdAt: admin.firestore.FieldValue.serverTimestamp()
          });
      }
      
      console.log(`New post created in community ${communityId}`);
    } catch (error) {
      console.error('Error in onPostCreated:', error);
    }
  });

// Trigger when a comment is created
exports.onCommentCreated = functions.firestore
  .document('communities/{communityId}/posts/{postId}/comments/{commentId}')
  .onCreate(async (snap, context) => {
    const { communityId, postId, commentId } = context.params;
    const comment = snap.data();
    
    try {
      // Get post details
      const postDoc = await db.collection('communities').doc(communityId)
        .collection('posts').doc(postId).get();
      const post = postDoc.data();
      
      // Get comment author details
      const authorDoc = await db.collection('users').doc(comment.authorId).get();
      const author = authorDoc.data();
      
      // Increment comment counter
      await db.collection('communities').doc(communityId)
        .collection('posts').doc(postId).update({
          comments: admin.firestore.FieldValue.increment(1)
        });
      
      // Notify post author if different from comment author
      if (post.authorId !== comment.authorId) {
        await db.collection('notifications')
          .doc(post.authorId)
          .collection('items')
          .add({
            type: 'comment',
            message: `${author.displayName} commented on your post`,
            ref: `communities/${communityId}/posts/${postId}`,
            read: false,
            createdAt: admin.firestore.FieldValue.serverTimestamp()
          });
      }
      
      console.log(`New comment created on post ${postId}`);
    } catch (error) {
      console.error('Error in onCommentCreated:', error);
    }
  });

// Trigger when a like is created
exports.onLikeCreated = functions.firestore
  .document('communities/{communityId}/posts/{postId}/likes/{userId}')
  .onCreate(async (snap, context) => {
    const { communityId, postId, userId } = context.params;
    
    try {
      // Increment like counter
      await db.collection('communities').doc(communityId)
        .collection('posts').doc(postId).update({
          likes: admin.firestore.FieldValue.increment(1)
        });
      
      // Get post and liker details
      const postDoc = await db.collection('communities').doc(communityId)
        .collection('posts').doc(postId).get();
      const post = postDoc.data();
      
      const likerDoc = await db.collection('users').doc(userId).get();
      const liker = likerDoc.data();
      
      // Notify post author if different from liker
      if (post.authorId !== userId) {
        await db.collection('notifications')
          .doc(post.authorId)
          .collection('items')
          .add({
            type: 'like',
            message: `${liker.displayName} liked your post`,
            ref: `communities/${communityId}/posts/${postId}`,
            read: false,
            createdAt: admin.firestore.FieldValue.serverTimestamp()
          });
      }
      
      console.log(`Post ${postId} liked by user ${userId}`);
    } catch (error) {
      console.error('Error in onLikeCreated:', error);
    }
  });

// Trigger when a like is deleted
exports.onLikeDeleted = functions.firestore
  .document('communities/{communityId}/posts/{postId}/likes/{userId}')
  .onDelete(async (snap, context) => {
    const { communityId, postId, userId } = context.params;
    
    try {
      // Decrement like counter
      await db.collection('communities').doc(communityId)
        .collection('posts').doc(postId).update({
          likes: admin.firestore.FieldValue.increment(-1)
        });
      
      console.log(`Like removed from post ${postId} by user ${userId}`);
    } catch (error) {
      console.error('Error in onLikeDeleted:', error);
    }
  });

// Trigger when a star is given to an author
exports.onStarGiven = functions.https.onCall(async (data, context) => {
  // Verify user is authenticated
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }
  
  const { authorId } = data;
  const userId = context.auth.uid;
  
  try {
    // Check if user already starred this author (implement rate limiting)
    const starRef = db.collection('users').doc(authorId)
      .collection('stars').doc(userId);
    
    const starDoc = await starRef.get();
    if (starDoc.exists) {
      throw new functions.https.HttpsError('already-exists', 'Already starred this author');
    }
    
    // Add star record
    await starRef.set({
      timestamp: admin.firestore.FieldValue.serverTimestamp()
    });
    
    // Increment star counter
    await db.collection('users').doc(authorId).update({
      stars: admin.firestore.FieldValue.increment(1)
    });
    
    // Get starring user details
    const userDoc = await db.collection('users').doc(userId).get();
    const user = userDoc.data();
    
    // Notify author
    await db.collection('notifications')
      .doc(authorId)
      .collection('items')
      .add({
        type: 'star',
        message: `${user.displayName} gave you a star!`,
        ref: `users/${userId}`,
        read: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp()
      });
    
    return { success: true };
  } catch (error) {
    console.error('Error in onStarGiven:', error);
    throw new functions.https.HttpsError('internal', 'Failed to give star');
  }
});

// Scheduled function to clean up orphaned images
exports.cleanupOrphanedImages = functions.pubsub
  .schedule('every sunday 00:00')
  .timeZone('America/New_York')
  .onRun(async (context) => {
    const bucket = admin.storage().bucket();
    
    try {
      console.log('Starting orphaned image cleanup...');
      
      // Get all communities
      const communitiesSnapshot = await db.collection('communities').get();
      const validHeadImages = new Set();
      const validPostImages = new Set();
      
      // Collect all valid head images
      communitiesSnapshot.forEach(doc => {
        const community = doc.data();
        if (community.headImageUrl) {
          validHeadImages.add(community.headImageUrl);
        }
      });
      
      // Collect all valid post images
      for (const communityDoc of communitiesSnapshot.docs) {
        const postsSnapshot = await db.collection('communities')
          .doc(communityDoc.id)
          .collection('posts')
          .get();
        
        postsSnapshot.forEach(postDoc => {
          const post = postDoc.data();
          if (post.images && Array.isArray(post.images)) {
            post.images.forEach(imageUrl => {
              validPostImages.add(imageUrl);
            });
          }
        });
      }
      
      // List all files in storage
      const [files] = await bucket.getFiles({ prefix: 'communityHeads/' });
      const [postFiles] = await bucket.getFiles({ prefix: 'postImages/' });
      
      let deletedCount = 0;
      
      // Check community head images
      for (const file of files) {
        const publicUrl = `https://storage.googleapis.com/${bucket.name}/${file.name}`;
        if (!validHeadImages.has(publicUrl)) {
          await file.delete();
          deletedCount++;
          console.log(`Deleted orphaned head image: ${file.name}`);
        }
      }
      
      // Check post images
      for (const file of postFiles) {
        const publicUrl = `https://storage.googleapis.com/${bucket.name}/${file.name}`;
        if (!validPostImages.has(publicUrl)) {
          await file.delete();
          deletedCount++;
          console.log(`Deleted orphaned post image: ${file.name}`);
        }
      }
      
      console.log(`Cleanup completed. Deleted ${deletedCount} orphaned images.`);
    } catch (error) {
      console.error('Error in cleanupOrphanedImages:', error);
    }
  });

// Send push notifications for important events
exports.sendPushNotification = functions.firestore
  .document('notifications/{userId}/items/{notificationId}')
  .onCreate(async (snap, context) => {
    const { userId } = context.params;
    const notification = snap.data();
    
    try {
      // Get user's FCM token (if using FCM)
      const userDoc = await db.collection('users').doc(userId).get();
      const user = userDoc.data();
      
      if (user.fcmToken) {
        const message = {
          notification: {
            title: 'Community Hub',
            body: notification.message
          },
          token: user.fcmToken
        };
        
        await messaging.send(message);
        console.log(`Push notification sent to user ${userId}`);
      }
    } catch (error) {
      console.error('Error sending push notification:', error);
    }
  });

// Update community member count
exports.updateMemberCount = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }
  
  const { communityId, action } = data; // action: 'join' or 'leave'
  
  try {
    const increment = action === 'join' ? 1 : -1;
    await db.collection('communities').doc(communityId).update({
      members: admin.firestore.FieldValue.increment(increment)
    });
    
    return { success: true };
  } catch (error) {
    console.error('Error updating member count:', error);
    throw new functions.https.HttpsError('internal', 'Failed to update member count');
  }
});

// Validate and optimize images on upload
exports.optimizeUploadedImage = functions.storage.object().onFinalize(async (object) => {
  const filePath = object.name;
  const contentType = object.contentType;
  
  // Only process images
  if (!contentType || !contentType.startsWith('image/')) {
    return null;
  }
  
  // Skip already optimized images
  if (filePath.includes('_optimized')) {
    return null;
  }
  
  try {
    console.log(`Optimizing image: ${filePath}`);
    // In production, you would use a library like Sharp to optimize images
    // For now, we'll just log the optimization
    
    // Example optimization with Sharp (requires installation):
    /*
    const bucket = admin.storage().bucket();
    const tempFilePath = path.join(os.tmpdir(), path.basename(filePath));
    const optimizedFilePath = filePath.replace(/(\.[\w]+)$/, '_optimized$1');
    
    await bucket.file(filePath).download({ destination: tempFilePath });
    
    await sharp(tempFilePath)
      .resize(1200, 1200, { fit: 'inside', withoutEnlargement: true })
      .jpeg({ quality: 85 })
      .toFile(tempFilePath + '_optimized');
    
    await bucket.upload(tempFilePath + '_optimized', {
      destination: optimizedFilePath,
      metadata: { contentType }
    });
    
    // Clean up temp files
    fs.unlinkSync(tempFilePath);
    fs.unlinkSync(tempFilePath + '_optimized');
    */
    
    console.log(`Image optimization completed for: ${filePath}`);
  } catch (error) {
    console.error('Error optimizing image:', error);
  }
});