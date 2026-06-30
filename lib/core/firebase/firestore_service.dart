import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get users =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get publicProfiles =>
      _firestore.collection('public_profiles');

  CollectionReference<Map<String, dynamic>> get quizCategories =>
      _firestore.collection('quiz_categories');

  CollectionReference<Map<String, dynamic>> get questions =>
      _firestore.collection('questions');

  CollectionReference<Map<String, dynamic>> get interviews =>
      _firestore.collection('interviews');

  CollectionReference<Map<String, dynamic>> get codingChallenges =>
      _firestore.collection('coding_challenges');

  CollectionReference<Map<String, dynamic>> get userActivity =>
      _firestore.collection('user_activity');

  CollectionReference<Map<String, dynamic>> get quizAttempts =>
      _firestore.collection('quiz_attempts');

  CollectionReference<Map<String, dynamic>> get codingAttempts =>
      _firestore.collection('coding_attempts');

  Future<void> addQuestion({
    required String question,
    required List<String> options,
    required String answer,
    required String difficulty,
    required String language,
  }) {
    return questions.add({
      'question': question,
      'options': options,
      'answer': answer,
      'difficulty': difficulty,
      'language': language,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveInterviewFeedback({
    required String userId,
    required String company,
    required String round,
    required String feedback,
    required int score,
  }) {
    return interviews.add({
      'userId': userId,
      'company': company,
      'round': round,
      'feedback': feedback,
      'score': score,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> recordModuleActivity({
    required String userId,
    required String module,
  }) {
    return userActivity.add({
      'userId': userId,
      'module': module,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveQuizAttempt({
    required String userId,
    required String category,
    required int score,
    required int total,
  }) {
    final accuracy = total == 0 ? 0 : score / total;
    return quizAttempts.add({
      'userId': userId,
      'category': category,
      'score': score,
      'total': total,
      'accuracy': accuracy,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveCodingAttempt({
    required String userId,
    required String language,
    required String challenge,
    required bool correct,
    required List<String> errors,
  }) {
    return codingAttempts.add({
      'userId': userId,
      'language': language,
      'challenge': challenge,
      'correct': correct,
      'errorSummary': errors.take(20).join('\n'),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
