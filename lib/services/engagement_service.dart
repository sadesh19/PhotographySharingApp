import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EngagementService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Toggle like on a post
  Future<void> toggleLike(String postId,
      {String collectionName = 'posts'}) async {
    if (currentUserId == null) return;

    final likeRef = _firestore
        .collection(collectionName)
        .doc(postId)
        .collection('likes')
        .doc(currentUserId);

    final postRef = _firestore.collection(collectionName).doc(postId);

    try {
      final likeDoc = await likeRef.get();

      if (likeDoc.exists) {
        // Unlike: Remove like document and decrement count
        await likeRef.delete();
        await postRef.update({
          'likesCount': FieldValue.increment(-1),
        });

        // Delete notification
        final notificationQuery = await _firestore
            .collection('notifications')
            .where('postId', isEqualTo: postId)
            .where('actorId', isEqualTo: currentUserId)
            .where('type', isEqualTo: 'like')
            .limit(1)
            .get();

        for (var doc in notificationQuery.docs) {
          await doc.reference.delete();
        }
      } else {
        // Like: Add like document and increment count
        await likeRef.set({
          'likedAt': FieldValue.serverTimestamp(),
          'userId': currentUserId,
        });
        await postRef.update({
          'likesCount': FieldValue.increment(1),
        });

        // Create notification (only if not liking own post)
        final postDoc = await postRef.get();
        final postData = postDoc.data() as Map<String, dynamic>?;
        final postOwnerId = postData?['userId'];

        if (postOwnerId != null && postOwnerId != currentUserId) {
          // Fetch actor's user data
          final userDoc =
              await _firestore.collection('users').doc(currentUserId).get();
          final userData = userDoc.data();

          await _firestore.collection('notifications').add({
            'type': 'like',
            'postId': postId,
            'postOwnerId': postOwnerId,
            'actorId': currentUserId,
            'actorUsername': userData?['username'] ?? 'user',
            'actorDisplayName': userData?['name'] ?? 'User',
            'postImageUrl': postData?['imageUrl'] ?? '',
            'createdAt': FieldValue.serverTimestamp(),
            'read': false,
          });
        }
      }
    } catch (e) {
      print('Error toggling like: $e');
      rethrow;
    }
  }

  // Check if current user has liked a post
  Future<bool> hasLiked(String postId,
      {String collectionName = 'posts'}) async {
    if (currentUserId == null) return false;

    try {
      final likeDoc = await _firestore
          .collection(collectionName)
          .doc(postId)
          .collection('likes')
          .doc(currentUserId)
          .get();

      return likeDoc.exists;
    } catch (e) {
      print('Error checking like status: $e');
      return false;
    }
  }

  // Add a comment to a post
  Future<void> addComment(String postId, String commentText,
      {String collectionName = 'posts'}) async {
    if (currentUserId == null || commentText.trim().isEmpty) return;

    final userDoc =
        await _firestore.collection('users').doc(currentUserId).get();
    final userData = userDoc.data();

    final commentRef = _firestore
        .collection(collectionName)
        .doc(postId)
        .collection('comments')
        .doc();

    final postRef = _firestore.collection(collectionName).doc(postId);

    try {
      await commentRef.set({
        'userId': currentUserId,
        'userName': userData?['username'] ?? 'User',
        'displayName': userData?['name'] ?? 'User',
        'text': commentText.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      await postRef.update({
        'commentsCount': FieldValue.increment(1),
      });

      // Create notification (only if not commenting on own post)
      final postDoc = await postRef.get();
      final postData = postDoc.data();
      final postOwnerId = postData?['userId'];

      if (postOwnerId != null && postOwnerId != currentUserId) {
        await _firestore.collection('notifications').add({
          'type': 'comment',
          'postId': postId,
          'postOwnerId': postOwnerId,
          'actorId': currentUserId,
          'actorUsername': userData?['username'] ?? 'user',
          'actorDisplayName': userData?['name'] ?? 'User',
          'postImageUrl': postData?['imageUrl'] ?? '',
          'commentText': commentText.trim(),
          'createdAt': FieldValue.serverTimestamp(),
          'read': false,
        });
      }
    } catch (e) {
      print('Error adding comment: $e');
      rethrow;
    }
  }

  // Get comments stream for a post
  Stream<QuerySnapshot> getCommentsStream(String postId,
      {String collectionName = 'posts'}) {
    return _firestore
        .collection(collectionName)
        .doc(postId)
        .collection('comments')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Toggle reshare on a post
  Future<void> toggleReshare(String postId,
      {String collectionName = 'posts'}) async {
    if (currentUserId == null) return;

    final reshareRef = _firestore
        .collection(collectionName)
        .doc(postId)
        .collection('reshares')
        .doc(currentUserId);

    final postRef = _firestore.collection(collectionName).doc(postId);

    try {
      final reshareDoc = await reshareRef.get();

      if (reshareDoc.exists) {
        // Unreshare: Remove reshare document and decrement count
        await reshareRef.delete();
        await postRef.update({
          'resharesCount': FieldValue.increment(-1),
        });

        // Delete notification
        final notificationQuery = await _firestore
            .collection('notifications')
            .where('postId', isEqualTo: postId)
            .where('actorId', isEqualTo: currentUserId)
            .where('type', isEqualTo: 'reshare')
            .limit(1)
            .get();

        for (var doc in notificationQuery.docs) {
          await doc.reference.delete();
        }
      } else {
        // Reshare: Add reshare document and increment count
        await reshareRef.set({
          'resharedAt': FieldValue.serverTimestamp(),
          'userId': currentUserId,
        });
        await postRef.update({
          'resharesCount': FieldValue.increment(1),
        });

        // Create notification (only if not resharing own post)
        final postDoc = await postRef.get();
        final postData = postDoc.data();
        final postOwnerId = postData?['userId'];

        if (postOwnerId != null && postOwnerId != currentUserId) {
          // Fetch actor's user data
          final userDoc =
              await _firestore.collection('users').doc(currentUserId).get();
          final userData = userDoc.data();

          await _firestore.collection('notifications').add({
            'type': 'reshare',
            'postId': postId,
            'postOwnerId': postOwnerId,
            'actorId': currentUserId,
            'actorUsername': userData?['username'] ?? 'user',
            'actorDisplayName': userData?['name'] ?? 'User',
            'postImageUrl': postData?['imageUrl'] ?? '',
            'createdAt': FieldValue.serverTimestamp(),
            'read': false,
          });
        }
      }
    } catch (e) {
      print('Error toggling reshare: $e');
      rethrow;
    }
  }

  // Check if current user has reshared a post
  Future<bool> hasReshared(String postId,
      {String collectionName = 'posts'}) async {
    if (currentUserId == null) return false;

    try {
      final reshareDoc = await _firestore
          .collection(collectionName)
          .doc(postId)
          .collection('reshares')
          .doc(currentUserId)
          .get();

      return reshareDoc.exists;
    } catch (e) {
      print('Error checking reshare status: $e');
      return false;
    }
  }

  // Get engagement counts for a post
  Stream<DocumentSnapshot> getPostEngagementStream(String postId,
      {String collectionName = 'posts'}) {
    return _firestore.collection(collectionName).doc(postId).snapshots();
  }
}
