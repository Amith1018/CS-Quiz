import 'dart:math';

import 'prep_content.dart';

class QuizQuestion {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.answer,
    required this.explanation,
    required this.difficulty,
    required this.isAiGenerated,
  });

  final String question;
  final List<String> options;
  final String answer;
  final String explanation;
  final String difficulty;
  final bool isAiGenerated;

  QuizQuestion copyWith({
    String? question,
    List<String>? options,
    String? answer,
    String? explanation,
    String? difficulty,
    bool? isAiGenerated,
  }) {
    return QuizQuestion(
      question: question ?? this.question,
      options: options ?? this.options,
      answer: answer ?? this.answer,
      explanation: explanation ?? this.explanation,
      difficulty: difficulty ?? this.difficulty,
      isAiGenerated: isAiGenerated ?? this.isAiGenerated,
    );
  }
}

class QuizQuestionBank {
  static const int sessionQuestionCount = 30;
  static const int secondsPerQuestion = 30;

  static final _random = Random();

  static List<QuizQuestion> generateSession(QuizCategory category) {
    final questions = <QuizQuestion>[];
    final seenPrompts = <String>{};
    final candidates = [
      ..._basicProgression,
      ..._templatesFor(category.title),
      ..._mediumProgression,
      ..._advancedProgression,
    ];

    for (
      var index = 0;
      index < candidates.length && questions.length < sessionQuestionCount;
      index++
    ) {
      final question = _buildProgressiveQuestion(
        category,
        candidates[index],
        index,
      );
      if (seenPrompts.add(_normalizePrompt(question.question))) {
        questions.add(question);
      }
    }

    return questions;
  }

  static QuizQuestion _buildProgressiveQuestion(
    QuizCategory category,
    _QuestionTemplate template,
    int index,
  ) {
    final difficulty = _difficultyForPosition(index);
    return QuizQuestion(
      question: template.question(category.title, index),
      options: _shuffle(template.options),
      answer: template.answer,
      explanation: template.explanation(category.title),
      difficulty: difficulty,
      isAiGenerated: false,
    );
  }

  static String _difficultyForPosition(int index) {
    if (index < 10) return 'Easy';
    if (index < 20) return 'Medium';
    return 'Hard';
  }

  static String _normalizePrompt(String prompt) {
    return prompt.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static QuizQuestion generateQuestion(QuizCategory category, int index) {
    final title = category.title;
    final templates = _templatesFor(title);
    final template = templates[_random.nextInt(templates.length)];
    final difficulty = index % 3 == 0
        ? 'Hard'
        : index % 3 == 1
        ? 'Medium'
        : 'Easy';

    return QuizQuestion(
      question: template.question(title, index),
      options: _shuffle(template.options),
      answer: template.answer,
      explanation: template.explanation(title),
      difficulty: difficulty,
      isAiGenerated: index >= templates.length,
    );
  }

  static List<String> _shuffle(List<String> options) {
    final copy = [...options];
    copy.shuffle(_random);
    return copy;
  }

  static String _scenarioFor(String topic, int seed) {
    const companies = [
      'Google',
      'Microsoft',
      'Amazon',
      'Meta',
      'TCS',
      'Infosys',
      'Wipro',
      'Accenture',
      'Zoho',
      'Flipkart',
    ];
    const situations = [
      'live coding round',
      'debugging round',
      'system trade-off discussion',
      'production incident review',
      'campus placement interview',
      'senior engineer follow-up',
      'take-home code review',
      'scalability discussion',
    ];
    final company = companies[seed.abs() % companies.length];
    final situation =
        situations[(seed ~/ companies.length).abs() % situations.length];
    return '$company $situation for $topic';
  }

  static final _basicProgression = [
    _QuestionTemplate(
      question: (topic, index) =>
          'What is the first thing to understand before solving a $topic question?',
      options: [
        'The goal and constraints',
        'Only the UI color',
        'The interviewer name',
        'A random shortcut',
      ],
      answer: 'The goal and constraints',
      explanation: (topic) =>
          'Clear goals and constraints prevent wrong assumptions before solving a $topic problem.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which habit is best while learning $topic fundamentals?',
      options: [
        'Connect each concept to a small example',
        'Memorize without practice',
        'Skip definitions',
        'Avoid revision',
      ],
      answer: 'Connect each concept to a small example',
      explanation: (topic) =>
          'Small examples make $topic concepts easier to remember and apply.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'When a $topic answer seems confusing, what should you check first?',
      options: [
        'The meaning of key terms',
        'The font family',
        'The app logo',
        'The result screen only',
      ],
      answer: 'The meaning of key terms',
      explanation: (topic) =>
          'Most beginner mistakes in $topic come from unclear terminology.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which response is strongest for a basic $topic MCQ?',
      options: [
        'Eliminate clearly wrong options first',
        'Choose the longest option always',
        'Guess before reading',
        'Ignore keywords',
      ],
      answer: 'Eliminate clearly wrong options first',
      explanation: (_) =>
          'Eliminating wrong answers improves accuracy and forces careful reading.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'What makes a $topic concept interview-ready at the basic level?',
      options: [
        'Definition plus one practical use',
        'Only a memorized line',
        'Unrelated jargon',
        'No example',
      ],
      answer: 'Definition plus one practical use',
      explanation: (topic) =>
          'A definition with usage shows that you understand $topic beyond memory.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which mistake should beginners avoid in $topic?',
      options: [
        'Skipping edge cases',
        'Reading the full question',
        'Testing examples',
        'Writing clear notes',
      ],
      answer: 'Skipping edge cases',
      explanation: (topic) =>
          'Edge cases often reveal whether a $topic answer is actually correct.',
    ),
    _QuestionTemplate(
      question: (topic, index) => 'How should you revise a weak $topic topic?',
      options: [
        'Practice one concept, then test it',
        'Only watch more videos',
        'Avoid questions',
        'Change topics immediately',
      ],
      answer: 'Practice one concept, then test it',
      explanation: (_) =>
          'Active practice is better than passive revision because it exposes gaps.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which clue helps identify the correct $topic answer?',
      options: [
        'Words like purpose, cost, and constraint',
        'Option order only',
        'Button shape',
        'Question number',
      ],
      answer: 'Words like purpose, cost, and constraint',
      explanation: (_) =>
          'Keywords tell you whether the question asks for definition, trade-off, or application.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'What should a beginner do after getting a $topic question wrong?',
      options: [
        'Read the explanation and retry a similar question',
        'Ignore it',
        'Delete notes',
        'Stop the quiz',
      ],
      answer: 'Read the explanation and retry a similar question',
      explanation: (_) =>
          'Review plus retry turns mistakes into usable memory.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which answer style is best for basic $topic interviews?',
      options: [
        'Short, clear, and example-based',
        'Long and unfocused',
        'Silent',
        'Only buzzwords',
      ],
      answer: 'Short, clear, and example-based',
      explanation: (_) =>
          'Simple structure helps interviewers follow your thinking.',
    ),
  ];

  static final _mediumProgression = [
    _QuestionTemplate(
      question: (topic, index) =>
          'In a ${_scenarioFor(topic, index)}, what should guide your $topic approach?',
      options: [
        'Requirements, trade-offs, and expected output',
        'Random preference',
        'Only the fastest typing speed',
        'Ignoring constraints',
      ],
      answer: 'Requirements, trade-offs, and expected output',
      explanation: (topic) =>
          'Applied $topic questions require matching the solution to real requirements.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'A teammate gives a different $topic solution. What is the best next step?',
      options: [
        'Compare correctness, complexity, and edge cases',
        'Reject it immediately',
        'Choose yours without review',
        'Avoid discussion',
      ],
      answer: 'Compare correctness, complexity, and edge cases',
      explanation: (_) =>
          'Medium questions often test judgment, not just memorized facts.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which signal shows that a $topic solution is practical?',
      options: [
        'It handles normal and boundary inputs',
        'It works only once',
        'It hides failure cases',
        'It has no explanation',
      ],
      answer: 'It handles normal and boundary inputs',
      explanation: (topic) =>
          'Practical $topic solutions work across expected and boundary cases.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'When debugging a $topic issue, what should you isolate first?',
      options: [
        'The smallest failing case',
        'The biggest unrelated module',
        'The app theme',
        'A random dependency',
      ],
      answer: 'The smallest failing case',
      explanation: (_) =>
          'A small failing case makes the cause easier to inspect and verify.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'How should you explain a medium-level $topic answer?',
      options: [
        'State approach, reason, complexity, and limitation',
        'Give only the answer',
        'Skip reasoning',
        'Change the question',
      ],
      answer: 'State approach, reason, complexity, and limitation',
      explanation: (_) =>
          'A complete explanation shows both correctness and awareness of trade-offs.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'A $topic solution passes samples but fails hidden tests. What is likely missing?',
      options: [
        'Edge-case handling',
        'A longer variable name',
        'A new logo',
        'More colors',
      ],
      answer: 'Edge-case handling',
      explanation: (_) =>
          'Hidden tests commonly check limits, empty inputs, duplicates, and invalid data.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'What improves confidence before submitting a $topic answer?',
      options: [
        'Dry run with at least two examples',
        'Skipping review',
        'Changing answer randomly',
        'Removing comments only',
      ],
      answer: 'Dry run with at least two examples',
      explanation: (_) =>
          'A dry run catches logic errors before final submission.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which choice shows applied understanding of $topic?',
      options: [
        'Choosing based on constraints',
        'Choosing based on guesswork',
        'Using every tool at once',
        'Avoiding examples',
      ],
      answer: 'Choosing based on constraints',
      explanation: (_) =>
          'Applied questions reward matching the method to the limits and goal.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'What should you do when two $topic options both look correct?',
      options: [
        'Check which one matches the exact wording',
        'Pick the first one always',
        'Ignore both',
        'Choose the shorter spelling',
      ],
      answer: 'Check which one matches the exact wording',
      explanation: (_) =>
          'MCQs often separate close answers through exact wording.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which result matters most in a placement-level $topic explanation?',
      options: [
        'Clear reasoning that can be verified',
        'Fast speech only',
        'More jargon',
        'No testing',
      ],
      answer: 'Clear reasoning that can be verified',
      explanation: (_) =>
          'Interviewers need to see how you reached the answer, not only the final choice.',
    ),
  ];

  static final _advancedProgression = [
    _QuestionTemplate(
      question: (topic, index) =>
          'In a hard $topic round, why should you state assumptions before solving?',
      options: [
        'They define the problem boundaries',
        'They replace the solution',
        'They hide uncertainty',
        'They make testing unnecessary',
      ],
      answer: 'They define the problem boundaries',
      explanation: (_) =>
          'Advanced questions are often ambiguous, so assumptions keep the solution grounded.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'A $topic design works today but may fail at scale. What should you discuss?',
      options: [
        'Bottlenecks, failure modes, and alternatives',
        'Only current success',
        'Unrelated UI choices',
        'Ignoring load',
      ],
      answer: 'Bottlenecks, failure modes, and alternatives',
      explanation: (_) =>
          'Advanced answers include what breaks and how the design can evolve.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'What separates an advanced $topic answer from a basic answer?',
      options: [
        'Trade-offs, constraints, and proof of correctness',
        'Longer sentences only',
        'More guessing',
        'Less testing',
      ],
      answer: 'Trade-offs, constraints, and proof of correctness',
      explanation: (_) =>
          'Advanced questions test depth, not just recognition.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'How should you respond if the interviewer changes a $topic constraint?',
      options: [
        'Re-evaluate the approach and explain the impact',
        'Keep the old answer unchanged',
        'Stop reasoning',
        'Ignore the change',
      ],
      answer: 'Re-evaluate the approach and explain the impact',
      explanation: (_) =>
          'Changing constraints can change the best solution, complexity, or data structure.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which advanced $topic habit reduces production risk?',
      options: [
        'Validate inputs and monitor failures',
        'Assume perfect users',
        'Hide errors',
        'Skip logs',
      ],
      answer: 'Validate inputs and monitor failures',
      explanation: (_) =>
          'Production-ready thinking includes prevention and detection of failures.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'In an advanced $topic explanation, when should you mention alternatives?',
      options: [
        'After explaining why the chosen approach fits',
        'Before understanding the problem',
        'Never',
        'Only if the answer is wrong',
      ],
      answer: 'After explaining why the chosen approach fits',
      explanation: (_) =>
          'Alternatives are useful when they clarify trade-offs instead of distracting from the answer.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'What should you optimize first in a hard $topic problem?',
      options: [
        'The actual bottleneck',
        'A random line',
        'The easiest file',
        'The visible label',
      ],
      answer: 'The actual bottleneck',
      explanation: (_) =>
          'Optimization should be based on measured or reasoned bottlenecks.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'A hard $topic answer has multiple valid solutions. What earns more credit?',
      options: [
        'Explaining why your solution fits the constraints',
        'Claiming every solution is equal',
        'Avoiding complexity',
        'Skipping examples',
      ],
      answer: 'Explaining why your solution fits the constraints',
      explanation: (_) =>
          'Placement interviews reward justified decisions more than memorized choices.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which final check is best before finishing a hard $topic question?',
      options: [
        'Review correctness, complexity, and edge cases',
        'Only count words',
        'Change the answer again',
        'Ignore the explanation',
      ],
      answer: 'Review correctness, complexity, and edge cases',
      explanation: (_) =>
          'A final check catches gaps and communicates disciplined problem solving.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'How should you handle uncertainty in an advanced $topic interview?',
      options: [
        'Be honest, reason aloud, and refine',
        'Pretend certainty',
        'Stay silent',
        'Skip the question instantly',
      ],
      answer: 'Be honest, reason aloud, and refine',
      explanation: (_) =>
          'Reasoning under uncertainty is often more valuable than pretending to know everything.',
    ),
  ];

  static List<_QuestionTemplate> _templatesFor(String title) {
    final normalized = title.toLowerCase();
    if (normalized.contains('interview speech')) {
      return normalized.contains('advanced')
          ? [..._advancedSpeech, ..._advancedPlacement]
          : [..._basicSpeech, ..._advancedPlacement];
    }
    if (normalized.contains('practical coding')) {
      return normalized.contains('advanced')
          ? [..._advancedPractical, ..._advancedPlacement]
          : [..._basicPractical, ..._advancedPlacement];
    }
    if (normalized.contains('data structures')) {
      return [..._dataStructures, ..._advancedPlacement];
    }
    if (normalized.contains('algorithm')) {
      return [..._algorithms, ..._advancedPlacement];
    }
    if (normalized.contains('dbms')) {
      return [..._dbms, ..._advancedPlacement];
    }
    if (normalized.contains('operating')) {
      return [..._os, ..._advancedPlacement];
    }
    if (normalized.contains('network')) {
      return [..._networks, ..._advancedPlacement];
    }
    if (normalized.contains('firebase')) {
      return [..._firebase, ..._advancedPlacement];
    }
    if (normalized.contains('html') ||
        normalized.contains('css') ||
        normalized.contains('react') ||
        normalized.contains('node')) {
      return [..._web, ..._advancedPlacement];
    }
    return [..._language, ..._advancedPlacement];
  }

  static final _language = [
    _QuestionTemplate(
      question: (topic, index) =>
          'In $topic, which concept best supports reusable and modular code?',
      options: [
        'Encapsulation',
        'Deadlock',
        'Packet switching',
        'Normalization',
      ],
      answer: 'Encapsulation',
      explanation: (topic) =>
          'Encapsulation groups data and behavior together, which improves reuse and maintainability in $topic.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which $topic feature is most useful for handling runtime errors safely?',
      options: [
        'Exception handling',
        'Primary key',
        'Subnet mask',
        'Page table',
      ],
      answer: 'Exception handling',
      explanation: (topic) =>
          'Exception handling separates error paths from normal control flow and makes $topic programs more reliable.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'In $topic, what is the main risk of global mutable state?',
      options: [
        'Hidden side effects',
        'Faster compilation',
        'Better indexing',
        'Lower latency always',
      ],
      answer: 'Hidden side effects',
      explanation: (topic) =>
          'Global mutable state can be changed from many places, making $topic code harder to test and debug.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which answer best describes polymorphism in $topic?',
      options: [
        'Same interface, different implementations',
        'Only one object in memory',
        'Sorting records by key',
        'Encrypting every variable',
      ],
      answer: 'Same interface, different implementations',
      explanation: (topic) =>
          'Polymorphism lets different types respond to the same interface with their own behavior.',
    ),
  ];

  static final _basicSpeech = [
    _QuestionTemplate(
      question: (topic, index) =>
          'In a basic interview answer, what should you do first?',
      options: [
        'Give a clear direct opening',
        'Start with unrelated details',
        'Speak without pauses',
        'Avoid the question',
      ],
      answer: 'Give a clear direct opening',
      explanation: (_) =>
          'A clear opening tells the interviewer you understood the question and gives confidence to the rest of the answer.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which habit improves communication during self-introduction?',
      options: [
        'Use point, example, result',
        'Memorize every word only',
        'Use long filler sentences',
        'Look away from the panel',
      ],
      answer: 'Use point, example, result',
      explanation: (_) =>
          'Point, example, result keeps answers structured, believable, and easy to follow.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'What shows confidence when answering an HR question?',
      options: [
        'Calm pace and specific example',
        'Very fast speech',
        'One-word answers',
        'Changing the topic',
      ],
      answer: 'Calm pace and specific example',
      explanation: (_) =>
          'A calm pace and example make the answer sound prepared without feeling robotic.',
    ),
  ];

  static final _advancedSpeech = [
    _QuestionTemplate(
      question: (topic, index) =>
          'In an advanced interview, how should you handle a question you partly know?',
      options: [
        'State assumptions and reason aloud',
        'Pretend you know everything',
        'Stay silent',
        'Ask to skip immediately',
      ],
      answer: 'State assumptions and reason aloud',
      explanation: (_) =>
          'Reasoning aloud shows communication, confidence, and problem-solving even when the answer is incomplete.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which closing line is strongest after explaining a project challenge?',
      options: [
        'Connect action to measurable result',
        'Say it was difficult only',
        'Repeat the question',
        'End without conclusion',
      ],
      answer: 'Connect action to measurable result',
      explanation: (_) =>
          'Advanced answers end with impact: what changed, improved, or was learned.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'What should you do when an interviewer challenges your solution?',
      options: [
        'Acknowledge, compare trade-offs, refine',
        'Argue without listening',
        'Drop all reasoning',
        'Give a memorized answer',
      ],
      answer: 'Acknowledge, compare trade-offs, refine',
      explanation: (_) =>
          'Strong candidates stay composed, compare alternatives, and improve the answer collaboratively.',
    ),
  ];

  static final _basicPractical = [
    _QuestionTemplate(
      question: (topic, index) =>
          'For a basic program to reverse a string, which edge case matters?',
      options: ['Empty string', 'Screen color', 'File icon', 'Button radius'],
      answer: 'Empty string',
      explanation: (_) =>
          'Empty input is a common practical coding edge case and should return an empty result.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which step proves a basic coding answer is correct?',
      options: [
        'Run sample input and expected output',
        'Only write comments',
        'Change variable names',
        'Skip testing',
      ],
      answer: 'Run sample input and expected output',
      explanation: (_) =>
          'Sample tests confirm the code matches the problem before discussing complexity.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'What is the best complexity for reversing a string of length n?',
      options: ['O(n)', 'O(1) always', 'O(n^3)', 'O(log n) always'],
      answer: 'O(n)',
      explanation: (_) =>
          'Every character must be visited once, so O(n) time is expected.',
    ),
  ];

  static final _advancedPractical = [
    _QuestionTemplate(
      question: (topic, index) =>
          'For an advanced practical task, what should you clarify before coding?',
      options: [
        'Constraints, duplicates, and invalid inputs',
        'Only font size',
        'The interviewer name',
        'The IDE theme',
      ],
      answer: 'Constraints, duplicates, and invalid inputs',
      explanation: (_) =>
          'Constraints and edge cases decide the correct algorithm and data structures.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which approach is suitable for checking balanced brackets?',
      options: ['Stack', 'SQL join', 'CSS grid', 'DNS cache'],
      answer: 'Stack',
      explanation: (_) =>
          'A stack tracks opening brackets and matches each closing bracket in order.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'What makes a coding answer interview-ready after it passes samples?',
      options: [
        'Explain complexity and edge cases',
        'Hide the code',
        'Avoid dry run',
        'Remove input validation',
      ],
      answer: 'Explain complexity and edge cases',
      explanation: (_) =>
          'Interviewers expect correctness, complexity, edge cases, and a dry run.',
    ),
  ];

  static final _web = [
    _QuestionTemplate(
      question: (topic, index) =>
          'In $topic, what improves first-screen loading performance the most?',
      options: [
        'Code splitting',
        'More inline styles',
        'Nested loops',
        'Dropping indexes',
      ],
      answer: 'Code splitting',
      explanation: (topic) =>
          'Code splitting loads only the code needed for the current view, improving perceived performance.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which security issue should a $topic developer guard against in user input?',
      options: [
        'Injection attacks',
        'Round robin scheduling',
        'Binary search',
        'Cache associativity',
      ],
      answer: 'Injection attacks',
      explanation: (topic) =>
          'Untrusted input can be used for injection attacks unless it is validated, escaped, or parameterized.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which principle is most important for responsive $topic interfaces?',
      options: [
        'Flexible layout',
        'Fixed 4K width',
        'No semantic HTML',
        'Blocking every request',
      ],
      answer: 'Flexible layout',
      explanation: (topic) =>
          'Flexible layouts adapt to screen size and make web experiences usable across devices.',
    ),
  ];

  static final _dataStructures = [
    _QuestionTemplate(
      question: (topic, index) => 'Which data structure follows LIFO order?',
      options: ['Stack', 'Queue', 'Graph', 'Trie'],
      answer: 'Stack',
      explanation: (_) =>
          'Stack uses last-in, first-out order: the last inserted item is removed first.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which structure is best for prefix search in dictionaries?',
      options: ['Trie', 'Stack', 'Heap', 'Circular queue'],
      answer: 'Trie',
      explanation: (_) =>
          'A trie stores characters along paths, making prefix lookup efficient.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which operation is usually O(1) average-case in a hash table?',
      options: [
        'Search by key',
        'Sorting all keys',
        'Finding median',
        'DFS traversal',
      ],
      answer: 'Search by key',
      explanation: (_) =>
          'Hash tables map keys to buckets, giving average constant-time search when collisions are controlled.',
    ),
  ];

  static final _algorithms = [
    _QuestionTemplate(
      question: (topic, index) =>
          'Which algorithmic technique is used by merge sort?',
      options: [
        'Divide and conquer',
        'Greedy only',
        'Backtracking only',
        'Hashing',
      ],
      answer: 'Divide and conquer',
      explanation: (_) =>
          'Merge sort divides the array, sorts subarrays, and merges the sorted results.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'What is the time complexity of binary search on a sorted array?',
      options: ['O(log n)', 'O(n)', 'O(n log n)', 'O(n^2)'],
      answer: 'O(log n)',
      explanation: (_) =>
          'Binary search halves the search space after each comparison.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which problem is commonly solved using dynamic programming?',
      options: [
        '0/1 Knapsack',
        'Printing hello world',
        'Opening a file',
        'Renaming a variable',
      ],
      answer: '0/1 Knapsack',
      explanation: (_) =>
          'Dynamic programming works well when problems have overlapping subproblems and optimal substructure.',
    ),
  ];

  static final _dbms = [
    _QuestionTemplate(
      question: (topic, index) => 'What does normalization mainly reduce?',
      options: ['Data redundancy', 'Network hops', 'CPU cores', 'Thread count'],
      answer: 'Data redundancy',
      explanation: (_) =>
          'Normalization organizes tables to reduce repeated data and update anomalies.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which key uniquely identifies a row in a relational table?',
      options: [
        'Primary key',
        'Foreign key only',
        'Candidate value',
        'Index page',
      ],
      answer: 'Primary key',
      explanation: (_) =>
          'A primary key uniquely identifies each record in a table.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which SQL clause filters grouped aggregate results?',
      options: ['HAVING', 'WHERE', 'ORDER BY', 'LIMIT'],
      answer: 'HAVING',
      explanation: (_) =>
          'HAVING filters after grouping, while WHERE filters rows before grouping.',
    ),
  ];

  static final _os = [
    _QuestionTemplate(
      question: (topic, index) =>
          'What condition occurs when processes wait forever for resources?',
      options: ['Deadlock', 'Paging', 'Spooling', 'Thrashing only'],
      answer: 'Deadlock',
      explanation: (_) =>
          'Deadlock happens when processes hold resources and wait indefinitely for each other.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which memory technique maps virtual addresses to physical memory?',
      options: ['Paging', 'DNS', 'Hashing', 'Normalization'],
      answer: 'Paging',
      explanation: (_) =>
          'Paging divides memory into fixed-size pages and frames for virtual memory management.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which scheduling algorithm can cause starvation?',
      options: [
        'Priority scheduling',
        'Round robin only',
        'FCFS never',
        'FIFO queue only',
      ],
      answer: 'Priority scheduling',
      explanation: (_) =>
          'Low-priority processes may starve if higher-priority work keeps arriving.',
    ),
  ];

  static final _networks = [
    _QuestionTemplate(
      question: (topic, index) =>
          'Which protocol reliably delivers ordered data?',
      options: ['TCP', 'UDP', 'IP', 'ARP'],
      answer: 'TCP',
      explanation: (_) =>
          'TCP provides reliable, ordered, connection-oriented delivery.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which layer is responsible for routing packets?',
      options: [
        'Network layer',
        'Application layer',
        'Session layer',
        'Physical layer',
      ],
      answer: 'Network layer',
      explanation: (_) =>
          'The network layer handles logical addressing and routing.',
    ),
    _QuestionTemplate(
      question: (topic, index) => 'What does DNS translate?',
      options: [
        'Domain names to IP addresses',
        'Ports to cables',
        'HTML to CSS',
        'RAM to disk',
      ],
      answer: 'Domain names to IP addresses',
      explanation: (_) =>
          'DNS resolves human-readable domain names into IP addresses.',
    ),
  ];

  static final _firebase = [
    _QuestionTemplate(
      question: (topic, index) =>
          'Which Firebase service stores user authentication accounts?',
      options: [
        'Firebase Authentication',
        'Firebase Storage',
        'Crashlytics',
        'Remote Config',
      ],
      answer: 'Firebase Authentication',
      explanation: (_) =>
          'Firebase Authentication manages sign-in providers and authenticated users.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which Firebase database is document-based and realtime-capable?',
      options: [
        'Cloud Firestore',
        'Cloud Functions',
        'Firebase Hosting',
        'App Check only',
      ],
      answer: 'Cloud Firestore',
      explanation: (_) =>
          'Cloud Firestore stores data in collections and documents with realtime listeners.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'What should protect Firestore data in production?',
      options: [
        'Security rules',
        'Only UI validation',
        'A bigger APK',
        'Debug signing',
      ],
      answer: 'Security rules',
      explanation: (_) =>
          'Security rules enforce server-side access control for Firestore reads and writes.',
    ),
  ];

  static final _advancedPlacement = [
    _QuestionTemplate(
      question: (topic, index) =>
          'A company coding round asks about $topic maintainability. Which practice is best?',
      options: [
        'Write small testable functions',
        'Duplicate logic everywhere',
        'Ignore edge cases',
        'Store secrets in source code',
      ],
      answer: 'Write small testable functions',
      explanation: (topic) =>
          'Small testable functions make $topic solutions easier to debug, review, and scale in interviews.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which approach is best before optimizing a $topic solution?',
      options: [
        'Measure complexity and bottlenecks',
        'Randomly rewrite all code',
        'Remove validation',
        'Use more global variables',
      ],
      answer: 'Measure complexity and bottlenecks',
      explanation: (topic) =>
          'Interviewers expect you to reason about time, space, and real bottlenecks before optimizing.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'For a hard $topic interview question, what should you clarify first?',
      options: [
        'Input constraints and edge cases',
        'The laptop brand',
        'The UI color',
        'The final score only',
      ],
      answer: 'Input constraints and edge cases',
      explanation: (topic) =>
          'Clarifying constraints and edge cases helps choose the correct approach and avoid hidden failures.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which answer shows stronger placement interview thinking in $topic?',
      options: [
        'Explain trade-offs clearly',
        'Give only the final answer',
        'Skip complexity analysis',
        'Avoid examples',
      ],
      answer: 'Explain trade-offs clearly',
      explanation: (topic) =>
          'Strong candidates explain why an approach works, what it costs, and when alternatives are better.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'What is the safest way to handle invalid input in a $topic solution?',
      options: [
        'Validate and return a clear result',
        'Crash silently',
        'Assume input is always perfect',
        'Hide the error',
      ],
      answer: 'Validate and return a clear result',
      explanation: (topic) =>
          'Production-quality and interview-ready solutions handle invalid inputs explicitly.',
    ),
    _QuestionTemplate(
      question: (topic, index) =>
          'Which skill is most important when explaining a $topic answer to an interviewer?',
      options: [
        'Step-by-step reasoning',
        'Speaking faster',
        'Using unrelated jargon',
        'Changing the question',
      ],
      answer: 'Step-by-step reasoning',
      explanation: (topic) =>
          'Step-by-step reasoning lets the interviewer follow your assumptions, design, and correctness proof.',
    ),
  ];
}

class _QuestionTemplate {
  const _QuestionTemplate({
    required this.question,
    required this.options,
    required this.answer,
    required this.explanation,
  });

  final String Function(String topic, int index) question;
  final List<String> options;
  final String answer;
  final String Function(String topic) explanation;
}
