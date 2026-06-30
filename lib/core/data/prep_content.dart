import 'package:flutter/material.dart';

class QuizCategory {
  const QuizCategory({
    required this.title,
    required this.group,
    required this.icon,
    required this.color,
    required this.totalQuestions,
    required this.accuracy,
  });

  final String title;
  final String group;
  final IconData icon;
  final Color color;
  final int totalQuestions;
  final double accuracy;
}

class CompanyPrep {
  const CompanyPrep({
    required this.name,
    required this.rounds,
    required this.color,
    required this.difficulty,
  });

  final String name;
  final int rounds;
  final Color color;
  final String difficulty;
}

class SkillProgress {
  const SkillProgress({
    required this.name,
    required this.value,
    required this.color,
  });

  final String name;
  final double value;
  final Color color;
}

class InterviewRound {
  const InterviewRound({
    required this.title,
    required this.questions,
    required this.icon,
  });

  final String title;
  final List<String> questions;
  final IconData icon;
}

class CompanyInterviewSet {
  const CompanyInterviewSet({
    required this.name,
    required this.focus,
    required this.color,
    required this.questions,
  });

  final String name;
  final String focus;
  final Color color;
  final List<String> questions;
}

class InterviewSpeechMode {
  const InterviewSpeechMode({
    required this.title,
    required this.focus,
    required this.icon,
    required this.color,
    required this.questions,
  });

  final String title;
  final String focus;
  final IconData icon;
  final Color color;
  final List<String> questions;
}

class PrepContent {
  static const interviewSpeechModes = [
    InterviewSpeechMode(
      title: 'Basic Interview Speech',
      focus: 'Clear introduction, calm pace, and confident short answers',
      icon: Icons.record_voice_over,
      color: Color(0xFF0F766E),
      questions: [
        'Introduce yourself in 60 seconds with education, skills, project, and goal.',
        'Tell me about your strengths using one real example.',
        'Explain your final year project to a non-technical interviewer.',
        'Why should we hire you? Answer with confidence and clarity.',
      ],
    ),
    InterviewSpeechMode(
      title: 'Advanced Interview Speech',
      focus: 'Structured answers, trade-offs, impact, and confident recovery',
      icon: Icons.psychology_alt,
      color: Color(0xFF7C3AED),
      questions: [
        'Explain a difficult project decision with problem, action, trade-off, and result.',
        'Answer a question you partly know by stating assumptions and reasoning aloud.',
        'Describe a time you handled feedback and improved your work.',
        'Defend a technical solution while staying open to interviewer challenges.',
      ],
    ),
  ];

  static const programming = [
    QuizCategory(
      title: 'C Programming',
      group: 'Programming Languages',
      icon: Icons.terminal,
      color: Color(0xFF2563EB),
      totalQuestions: 120,
      accuracy: .82,
    ),
    QuizCategory(
      title: 'C++',
      group: 'Programming Languages',
      icon: Icons.memory,
      color: Color(0xFF7C3AED),
      totalQuestions: 105,
      accuracy: .76,
    ),
    QuizCategory(
      title: 'Python',
      group: 'Programming Languages',
      icon: Icons.code,
      color: Color(0xFF059669),
      totalQuestions: 140,
      accuracy: .88,
    ),
    QuizCategory(
      title: 'Java',
      group: 'Programming Languages',
      icon: Icons.coffee,
      color: Color(0xFFDC2626),
      totalQuestions: 130,
      accuracy: .74,
    ),
    QuizCategory(
      title: 'JavaScript',
      group: 'Programming Languages',
      icon: Icons.javascript,
      color: Color(0xFFCA8A04),
      totalQuestions: 110,
      accuracy: .79,
    ),
    QuizCategory(
      title: 'Dart',
      group: 'Programming Languages',
      icon: Icons.flutter_dash,
      color: Color(0xFF0284C7),
      totalQuestions: 90,
      accuracy: .71,
    ),
    QuizCategory(
      title: 'PHP',
      group: 'Programming Languages',
      icon: Icons.webhook,
      color: Color(0xFF4F46E5),
      totalQuestions: 80,
      accuracy: .68,
    ),
    QuizCategory(
      title: 'Kotlin',
      group: 'Programming Languages',
      icon: Icons.android,
      color: Color(0xFF9333EA),
      totalQuestions: 85,
      accuracy: .72,
    ),
    QuizCategory(
      title: 'Swift',
      group: 'Programming Languages',
      icon: Icons.phone_iphone,
      color: Color(0xFFEA580C),
      totalQuestions: 70,
      accuracy: .65,
    ),
  ];

  static const web = [
    QuizCategory(
      title: 'HTML',
      group: 'Web Technologies',
      icon: Icons.html,
      color: Color(0xFFEA580C),
      totalQuestions: 75,
      accuracy: .91,
    ),
    QuizCategory(
      title: 'CSS',
      group: 'Web Technologies',
      icon: Icons.css,
      color: Color(0xFF2563EB),
      totalQuestions: 85,
      accuracy: .86,
    ),
    QuizCategory(
      title: 'React',
      group: 'Web Technologies',
      icon: Icons.view_quilt,
      color: Color(0xFF0891B2),
      totalQuestions: 100,
      accuracy: .77,
    ),
    QuizCategory(
      title: 'Node.js',
      group: 'Web Technologies',
      icon: Icons.hub,
      color: Color(0xFF16A34A),
      totalQuestions: 95,
      accuracy: .73,
    ),
    QuizCategory(
      title: 'Firebase',
      group: 'Web Technologies',
      icon: Icons.local_fire_department,
      color: Color(0xFFF59E0B),
      totalQuestions: 65,
      accuracy: .81,
    ),
  ];

  static const subjects = [
    QuizCategory(
      title: 'DBMS',
      group: 'Computer Science Subjects',
      icon: Icons.storage,
      color: Color(0xFF0F766E),
      totalQuestions: 160,
      accuracy: .69,
    ),
    QuizCategory(
      title: 'Operating Systems',
      group: 'Computer Science Subjects',
      icon: Icons.desktop_windows,
      color: Color(0xFF475569),
      totalQuestions: 150,
      accuracy: .64,
    ),
    QuizCategory(
      title: 'Computer Networks',
      group: 'Computer Science Subjects',
      icon: Icons.router,
      color: Color(0xFF2563EB),
      totalQuestions: 145,
      accuracy: .66,
    ),
    QuizCategory(
      title: 'Data Structures',
      group: 'Computer Science Subjects',
      icon: Icons.account_tree,
      color: Color(0xFF7C3AED),
      totalQuestions: 180,
      accuracy: .78,
    ),
    QuizCategory(
      title: 'Algorithms',
      group: 'Computer Science Subjects',
      icon: Icons.auto_graph,
      color: Color(0xFFDB2777),
      totalQuestions: 175,
      accuracy: .71,
    ),
    QuizCategory(
      title: 'Software Engineering',
      group: 'Computer Science Subjects',
      icon: Icons.architecture,
      color: Color(0xFF0891B2),
      totalQuestions: 100,
      accuracy: .83,
    ),
    QuizCategory(
      title: 'Cyber Security',
      group: 'Computer Science Subjects',
      icon: Icons.security,
      color: Color(0xFFDC2626),
      totalQuestions: 120,
      accuracy: .62,
    ),
    QuizCategory(
      title: 'AI & Machine Learning',
      group: 'Computer Science Subjects',
      icon: Icons.psychology,
      color: Color(0xFF9333EA),
      totalQuestions: 125,
      accuracy: .75,
    ),
  ];

  static const companies = [
    CompanyPrep(
      name: 'Google',
      rounds: 5,
      color: Color(0xFF2563EB),
      difficulty: 'Hard',
    ),
    CompanyPrep(
      name: 'Microsoft',
      rounds: 4,
      color: Color(0xFF16A34A),
      difficulty: 'Hard',
    ),
    CompanyPrep(
      name: 'Amazon',
      rounds: 5,
      color: Color(0xFFF59E0B),
      difficulty: 'Hard',
    ),
    CompanyPrep(
      name: 'Infosys',
      rounds: 3,
      color: Color(0xFF0891B2),
      difficulty: 'Medium',
    ),
    CompanyPrep(
      name: 'TCS',
      rounds: 3,
      color: Color(0xFF4F46E5),
      difficulty: 'Medium',
    ),
    CompanyPrep(
      name: 'Wipro',
      rounds: 3,
      color: Color(0xFF7C3AED),
      difficulty: 'Medium',
    ),
    CompanyPrep(
      name: 'Accenture',
      rounds: 4,
      color: Color(0xFFDB2777),
      difficulty: 'Medium',
    ),
    CompanyPrep(
      name: 'Meta',
      rounds: 5,
      color: Color(0xFF0284C7),
      difficulty: 'Hard',
    ),
  ];

  static const skills = [
    SkillProgress(name: 'DSA', value: .78, color: Color(0xFF7C3AED)),
    SkillProgress(name: 'DBMS', value: .69, color: Color(0xFF0F766E)),
    SkillProgress(name: 'OS', value: .64, color: Color(0xFF475569)),
    SkillProgress(name: 'Communication', value: .82, color: Color(0xFF2563EB)),
    SkillProgress(name: 'Coding MCQs', value: .74, color: Color(0xFFDB2777)),
  ];

  static const interviewRounds = [
    InterviewRound(
      title: 'HR Interview',
      icon: Icons.groups,
      questions: [
        'Tell me about yourself.',
        'Why should we hire you?',
        'What are your strengths?',
        'Explain your final year project.',
        'Describe a time you solved a real problem under deadline pressure.',
        'How did you contribute to your project team?',
        'Tell me about a mistake you made and how you fixed it.',
        'How would you explain your project to a non-technical HR panel?',
      ],
    ),
    InterviewRound(
      title: 'Technical Interview',
      icon: Icons.integration_instructions,
      questions: [
        'Explain OOP concepts.',
        'Difference between Stack and Queue.',
        'What is DBMS normalization?',
        'Explain REST API.',
        'What is Firebase?',
        'Your Flutter app is slow on startup. How would you debug it?',
        'A Firestore query is expensive. What practical changes would you make?',
        'How do you secure Firebase Authentication and Firestore rules?',
        'A user reports wrong quiz scores. How would you trace the bug?',
        'How would you design offline support for quiz attempts?',
        'Explain how you would profile memory leaks in a mobile app.',
        'How do indexes change read performance and write cost in a database?',
        'When would you choose REST, GraphQL, or realtime listeners?',
      ],
    ),
    InterviewRound(
      title: 'Coding Interview',
      icon: Icons.data_object,
      questions: [
        'Solve two-sum and explain the time and space complexity.',
        'Find the longest substring without repeating characters.',
        'Merge overlapping intervals from a meeting schedule.',
        'Detect a cycle in a linked list and explain why it works.',
        'Return the kth largest element from an unsorted array.',
        'Find the first and last position of a target in a sorted array.',
        'Design an LRU cache with O(1) get and put.',
        'Count islands in a 2D grid using BFS or DFS.',
        'Find the shortest path in an unweighted graph.',
        'Validate balanced brackets with a stack.',
        'Write a function to debounce rapid button clicks.',
        'Write an SQL query for top scorers.',
        'Given an array of marks, find the top three unique scores.',
        'Detect duplicate emails in a registration list.',
        'Write logic to calculate quiz accuracy with negative marking.',
        'Find the first non-repeating character in a string.',
        'Design a function to validate strong passwords.',
      ],
    ),
    InterviewRound(
      title: 'System Design Interview',
      icon: Icons.schema,
      questions: [
        'Design a URL shortener.',
        'Design a notification service.',
        'How would you scale a quiz platform?',
        'Design an AI mock interview platform for 10,000 daily users.',
        'Design a leaderboard that updates after every quiz result.',
        'Design a question bank service with random questions and difficulty filters.',
        'Design a Firebase-based placement preparation app architecture.',
      ],
    ),
  ];

  static const companyInterviewSets = [
    CompanyInterviewSet(
      name: 'Google',
      focus: 'DSA depth, clean reasoning, ambiguity handling',
      color: Color(0xFF2563EB),
      questions: [
        'Google-style: Design autocomplete suggestions for millions of queries.',
        'Google-style: Solve minimum window substring and explain edge cases.',
        'Google-style: How would you rank search results when signals conflict?',
        'Google-style: Optimize a slow graph traversal without changing output.',
      ],
    ),
    CompanyInterviewSet(
      name: 'Microsoft',
      focus: 'practical design, debugging, product thinking',
      color: Color(0xFF16A34A),
      questions: [
        'Microsoft-style: Design collaborative document editing conflict handling.',
        'Microsoft-style: Debug an API that fails only for enterprise tenants.',
        'Microsoft-style: Implement rate limiting for a public endpoint.',
        'Microsoft-style: Explain how you would migrate a legacy module safely.',
      ],
    ),
    CompanyInterviewSet(
      name: 'Amazon',
      focus: 'scalability, ownership, leadership principles',
      color: Color(0xFFF59E0B),
      questions: [
        'Amazon-style: Design order tracking that survives traffic spikes.',
        'Amazon-style: Find top K frequent items from a large event stream.',
        'Amazon-style: Tell me about a time you owned a difficult technical decision.',
        'Amazon-style: How would you reduce checkout latency by 40 percent?',
      ],
    ),
    CompanyInterviewSet(
      name: 'Meta',
      focus: 'product scale, feeds, realtime systems',
      color: Color(0xFF0284C7),
      questions: [
        'Meta-style: Design a news feed ranking pipeline.',
        'Meta-style: Detect duplicate posts at social-network scale.',
        'Meta-style: Build a realtime typing indicator for millions of chats.',
        'Meta-style: Explain trade-offs in client-side caching for feeds.',
      ],
    ),
    CompanyInterviewSet(
      name: 'TCS',
      focus: 'fundamentals, coding clarity, service readiness',
      color: Color(0xFF4F46E5),
      questions: [
        'TCS-style: Explain OOP with one project example.',
        'TCS-style: Write logic to remove duplicates from an array.',
        'TCS-style: How do you handle exceptions in production code?',
        'TCS-style: Explain joins with a simple employee-department query.',
      ],
    ),
    CompanyInterviewSet(
      name: 'Infosys',
      focus: 'aptitude-to-code transition, DBMS, project clarity',
      color: Color(0xFF0891B2),
      questions: [
        'Infosys-style: Normalize a student-course table and explain why.',
        'Infosys-style: Convert a nested loop solution to a hash-map solution.',
        'Infosys-style: Explain your project architecture in two minutes.',
        'Infosys-style: Find the missing number from 1 to n.',
      ],
    ),
    CompanyInterviewSet(
      name: 'Wipro',
      focus: 'communication, SDLC, applied programming',
      color: Color(0xFF7C3AED),
      questions: [
        'Wipro-style: Explain agile sprint flow using your project experience.',
        'Wipro-style: Write password validation logic with edge cases.',
        'Wipro-style: How would you test a login page end to end?',
        'Wipro-style: Explain inheritance and composition with examples.',
      ],
    ),
    CompanyInterviewSet(
      name: 'Accenture',
      focus: 'cloud, consulting scenarios, client impact',
      color: Color(0xFFDB2777),
      questions: [
        'Accenture-style: Move a monolith feature to cloud services safely.',
        'Accenture-style: Design role-based access for a client dashboard.',
        'Accenture-style: Explain how you estimate and communicate delivery risk.',
        'Accenture-style: Debug a production issue while keeping stakeholders updated.',
      ],
    ),
  ];

  static List<QuizCategory> get allCategories => [
    ...programming,
    ...web,
    ...subjects,
  ];
}
