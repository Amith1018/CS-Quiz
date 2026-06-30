import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/firebase/firestore_service.dart';
import '../../../core/state/auth_state.dart';

class CodingChallengeScreen extends StatefulWidget {
  const CodingChallengeScreen({super.key});

  @override
  State<CodingChallengeScreen> createState() => _CodingChallengeScreenState();
}

class _CodingChallengeScreenState extends State<CodingChallengeScreen> {
  final _code = TextEditingController();
  int _languageIndex = 0;
  int _questionNumber = 1;
  _CheckResult? _result;

  _LanguageChallenge get _challenge {
    final language = _languages[_languageIndex];
    final problem = _problems[(_questionNumber - 1) % _problems.length];
    return _LanguageChallenge(
      language: language.name,
      title: problem.title,
      prompt: problem.prompt,
      sampleInput: problem.sampleInput,
      sampleOutput: problem.sampleOutput,
      requiredTokens: [...language.requiredTokens, ...problem.requiredTokens],
      logicPatterns: problem.logicPatterns,
      concept: problem.concept,
    );
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Practical Coding Lab')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _ChallengeHeader(challenge: _challenge),
            const SizedBox(height: 12),
            CodingLanguageWidget(
              selectedIndex: _languageIndex,
              onChanged: (value) {
                setState(() {
                  _languageIndex = value;
                  _code.clear();
                  _result = null;
                });
              },
            ),
            const SizedBox(height: 12),
            _CodeSymbolBar(onInsert: _insertSymbol),
            const SizedBox(height: 8),
            Shortcuts(
              shortcuts: {
                LogicalKeySet(
                  LogicalKeyboardKey.control,
                  LogicalKeyboardKey.keyV,
                ): const DoNothingIntent(),
                LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.keyV):
                    const DoNothingIntent(),
              },
              child: Actions(
                actions: {
                  DoNothingIntent: CallbackAction<DoNothingIntent>(
                    onInvoke: (_) {
                      _showPasteBlocked();
                      return null;
                    },
                  ),
                },
                child: TextField(
                  controller: _code,
                  minLines: 14,
                  maxLines: 20,
                  style: const TextStyle(fontFamily: 'monospace'),
                  contextMenuBuilder: (context, editableTextState) {
                    final items = editableTextState.contextMenuButtonItems
                        .where(
                          (item) =>
                              item.type != ContextMenuButtonType.paste &&
                              item.type != ContextMenuButtonType.copy &&
                              item.type != ContextMenuButtonType.cut,
                        )
                        .toList();
                    return AdaptiveTextSelectionToolbar.buttonItems(
                      anchors: editableTextState.contextMenuAnchors,
                      buttonItems: items,
                    );
                  },
                  decoration: InputDecoration(
                    labelText: 'Write your ${_challenge.language} program',
                    helperText:
                        'Paste, copy, and cut are disabled in this lab.',
                    alignLabelWithHint: true,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _CodingEvaluationBottomWidget(
              result: _result,
              onEvaluate: _checkSolution,
              onNextQuestion: _nextQuestion,
            ),
          ],
        ),
      ),
    );
  }

  void _showPasteBlocked() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Paste is disabled in coding practice.')),
    );
  }

  void _nextQuestion() {
    setState(() {
      _questionNumber++;
      _code.clear();
      _result = null;
    });
  }

  void _insertSymbol(String symbol) {
    final selection = _code.selection;
    final current = _code.text;
    final start = selection.start < 0 ? current.length : selection.start;
    final end = selection.end < 0 ? current.length : selection.end;
    final updated = current.replaceRange(start, end, symbol);
    final cursor = start + symbol.length;
    _code.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }

  Future<void> _checkSolution() async {
    final code = _code.text.trim();
    final issues = _findIssues(code);
    final correct = issues.isEmpty;
    setState(() {
      _result = _CheckResult(
        correct: correct,
        title: correct ? 'Looks correct' : 'Needs changes',
        message: correct
            ? 'Your program has the expected structure, ${_challenge.concept.toLowerCase()} logic, and sample output handling.'
            : 'Fix the highlighted problems below, then evaluate again.',
        issues: issues,
      );
    });

    final userId = context.read<AuthState>().user?.uid;
    if (userId == null) return;
    try {
      await FirestoreService().saveCodingAttempt(
        userId: userId,
        language: _challenge.language,
        challenge: _challenge.title,
        correct: correct,
        errors: issues
            .map((issue) => '${issue.location}: ${issue.reason}')
            .toList(),
      );
    } on Object {
      // Do not block feedback if the database is unavailable.
    }
  }

  List<_CodeIssue> _findIssues(String code) {
    final lower = code.toLowerCase();
    final issues = <_CodeIssue>[];

    if (code.isEmpty) {
      return const [
        _CodeIssue(
          location: 'Line 1',
          reason: 'No code was entered.',
          fix: 'Type a complete solution before evaluating.',
        ),
      ];
    }

    for (final token in _challenge.requiredTokens) {
      if (!lower.contains(token.toLowerCase())) {
        issues.add(
          _CodeIssue(
            location: 'Program structure',
            reason: 'Missing required ${_challenge.language} token "$token".',
            fix:
                'Add "$token" so the solution looks like a complete ${_challenge.language} program.',
          ),
        );
      }
    }

    final hasReverseLogic = _challenge.logicPatterns.any(
      (pattern) => pattern.hasMatch(code),
    );
    if (!hasReverseLogic) {
      issues.add(
        _CodeIssue(
          location: '${_challenge.concept} logic',
          reason: 'The checker cannot see the expected algorithm pattern.',
          fix:
              'Add clear ${_challenge.concept.toLowerCase()} logic for this problem.',
        ),
      );
    }

    final sampleAware =
        lower.contains(_challenge.sampleInput.toLowerCase()) ||
        lower.contains('hello') ||
        lower.contains(_challenge.sampleOutput.toLowerCase()) ||
        lower.contains('print') ||
        lower.contains('cout') ||
        lower.contains('console.log') ||
        lower.contains('echo');
    if (!sampleAware) {
      issues.add(
        const _CodeIssue(
          location: 'Output',
          reason: 'The checker cannot see output for the sample result.',
          fix: 'Print or return the expected sample output.',
        ),
      );
    }

    final lines = code.split('\n');
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trimRight();
      if (_looksLikeMissingSemicolon(line)) {
        issues.add(
          _CodeIssue(
            location: 'Line ${i + 1}',
            reason: 'This statement may be missing a semicolon.',
            fix: 'End the statement with ";" if your language requires it.',
          ),
        );
      }
    }

    if (_count(code, '(') != _count(code, ')')) {
      issues.add(
        const _CodeIssue(
          location: 'Parentheses',
          reason: 'Opening and closing parentheses are not balanced.',
          fix: 'Check function calls, conditions, and loop headers.',
        ),
      );
    }
    if (_count(code, '{') != _count(code, '}')) {
      issues.add(
        const _CodeIssue(
          location: 'Braces',
          reason: 'Opening and closing braces are not balanced.',
          fix: 'Check class, function, loop, and if blocks.',
        ),
      );
    }

    return issues;
  }

  bool _looksLikeMissingSemicolon(String line) {
    if (![
      'C',
      'C++',
      'Java',
      'JavaScript',
      'Dart',
      'PHP',
    ].contains(_challenge.language)) {
      return false;
    }
    if (line.isEmpty ||
        line.endsWith(';') ||
        line.endsWith('{') ||
        line.endsWith('}') ||
        line.startsWith('//') ||
        line.startsWith('#') ||
        line.startsWith('<?')) {
      return false;
    }
    return RegExp(
      r'^(return|print|printf|cout|console\.log|echo|[A-Za-z_].*=).+',
    ).hasMatch(line);
  }

  int _count(String value, String token) => token.allMatches(value).length;
}

class _CodingEvaluationBottomWidget extends StatelessWidget {
  const _CodingEvaluationBottomWidget({
    required this.result,
    required this.onEvaluate,
    required this.onNextQuestion,
  });

  final _CheckResult? result;
  final VoidCallback onEvaluate;
  final VoidCallback onNextQuestion;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: onEvaluate,
              icon: const Icon(Icons.fact_check),
              label: const Text('Evaluate Code'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: onNextQuestion,
              icon: const Icon(Icons.skip_next),
              label: const Text('Next Coding'),
            ),
            const SizedBox(height: 12),
            if (result == null)
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.rule),
                title: Text('Result will appear here'),
                subtitle: Text(
                  'Write your code, then evaluate to see errors and result.',
                ),
              )
            else
              _ResultCard(result: result!),
          ],
        ),
      ),
    );
  }
}

class CodingLanguageWidget extends StatelessWidget {
  const CodingLanguageWidget({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.terminal),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Coding Languages',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: selectedIndex,
              decoration: const InputDecoration(
                labelText: 'Choose language',
                border: OutlineInputBorder(),
              ),
              items: [
                for (var i = 0; i < _languages.length; i++)
                  DropdownMenuItem(value: i, child: Text(_languages[i].name)),
              ],
              onChanged: (value) {
                if (value == null) return;
                onChanged(value);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CodeSymbolBar extends StatelessWidget {
  const _CodeSymbolBar({required this.onInsert});

  final ValueChanged<String> onInsert;

  static const _symbols = [
    ';',
    ':',
    '{',
    '}',
    '(',
    ')',
    '[',
    ']',
    '=',
    '==',
    '!=',
    '<',
    '>',
    '+',
    '-',
    '*',
    '/',
    '"',
    "'",
    '_',
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        height: 52,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          scrollDirection: Axis.horizontal,
          itemCount: _symbols.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final symbol = _symbols[index];
            return ActionChip(
              label: Text(symbol),
              onPressed: () => onInsert(symbol),
            );
          },
        ),
      ),
    );
  }
}

class _ChallengeHeader extends StatelessWidget {
  const _ChallengeHeader({required this.challenge});

  final _LanguageChallenge challenge;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.code),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    challenge.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(challenge.prompt),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text(challenge.language)),
                const Chip(label: Text('Practical')),
                Chip(label: Text(challenge.concept)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Sample: "${challenge.sampleInput}" -> "${challenge.sampleOutput}"',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final _CheckResult result;

  @override
  Widget build(BuildContext context) {
    final color = result.correct
        ? Colors.green
        : Theme.of(context).colorScheme.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            result.correct ? Icons.check_circle : Icons.error_outline,
            color: color,
          ),
          title: Text(result.title),
          subtitle: Text(result.message),
        ),
        if (result.issues.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text(
            'Errors to fix',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          for (final issue in result.issues)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.close, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${issue.location}: ',
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                          TextSpan(text: '${issue.reason}\n'),
                          TextSpan(text: 'Fix: ${issue.fix}'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _CheckResult {
  const _CheckResult({
    required this.correct,
    required this.title,
    required this.message,
    required this.issues,
  });

  final bool correct;
  final String title;
  final String message;
  final List<_CodeIssue> issues;
}

class _CodeIssue {
  const _CodeIssue({
    required this.location,
    required this.reason,
    required this.fix,
  });

  final String location;
  final String reason;
  final String fix;
}

class _LanguageChallenge {
  const _LanguageChallenge({
    required this.language,
    required this.title,
    required this.prompt,
    required this.sampleInput,
    required this.sampleOutput,
    required this.requiredTokens,
    required this.logicPatterns,
    required this.concept,
  });

  final String language;
  final String title;
  final String prompt;
  final String sampleInput;
  final String sampleOutput;
  final List<String> requiredTokens;
  final List<RegExp> logicPatterns;
  final String concept;
}

class _LanguageSpec {
  const _LanguageSpec({required this.name, required this.requiredTokens});

  final String name;
  final List<String> requiredTokens;
}

class _CodingProblem {
  const _CodingProblem({
    required this.title,
    required this.prompt,
    required this.sampleInput,
    required this.sampleOutput,
    required this.requiredTokens,
    required this.logicPatterns,
    required this.concept,
  });

  final String title;
  final String prompt;
  final String sampleInput;
  final String sampleOutput;
  final List<String> requiredTokens;
  final List<RegExp> logicPatterns;
  final String concept;
}

final _reversePatterns = [
  RegExp(r'for\s*\(.+--'),
  RegExp(r'while\s*\('),
  RegExp(r'reverse\s*\('),
  RegExp(r'\[::-1\]'),
  RegExp(r'\.split\(.+\)\.reverse\('),
  RegExp(r'reversed\s*\('),
];

final _duplicatePatterns = [
  RegExp(r'\bset\b', caseSensitive: false),
  RegExp(r'\bhash\b', caseSensitive: false),
  RegExp(r'\bmap\b', caseSensitive: false),
  RegExp(r'\bdict\b', caseSensitive: false),
  RegExp(r'\bcontains\b', caseSensitive: false),
];

final _stackPatterns = [
  RegExp(r'\bstack\b', caseSensitive: false),
  RegExp(r'\bpush\b', caseSensitive: false),
  RegExp(r'\bpop\b', caseSensitive: false),
  RegExp(r'\[\]', caseSensitive: false),
];

final _maxPatterns = [
  RegExp(r'\bmax\b', caseSensitive: false),
  RegExp(r'>'),
  RegExp(r'for\s*\('),
  RegExp(r'\bfor\b', caseSensitive: false),
];

final _countPatterns = [
  RegExp(r'\bcount\b', caseSensitive: false),
  RegExp(r'\bmap\b', caseSensitive: false),
  RegExp(r'\bdict\b', caseSensitive: false),
  RegExp(r'\bfrequency\b', caseSensitive: false),
];

final _languages = [
  _LanguageSpec(name: 'C', requiredTokens: ['#include', 'int main', 'printf']),
  _LanguageSpec(name: 'C++', requiredTokens: ['#include', 'int main', 'cout']),
  _LanguageSpec(name: 'Python', requiredTokens: ['print']),
  _LanguageSpec(
    name: 'Java',
    requiredTokens: ['class', 'main', 'System.out.print'],
  ),
  _LanguageSpec(name: 'JavaScript', requiredTokens: ['console.log']),
  _LanguageSpec(name: 'Dart', requiredTokens: ['void main', 'print']),
  _LanguageSpec(name: 'PHP', requiredTokens: ['<?php', 'echo']),
  _LanguageSpec(name: 'Kotlin', requiredTokens: ['fun main', 'println']),
  _LanguageSpec(name: 'Swift', requiredTokens: ['import', 'print']),
];

final _problems = [
  _CodingProblem(
    title: 'Reverse a String',
    prompt: 'Write a program that reads a string and prints it reversed.',
    sampleInput: 'hello',
    sampleOutput: 'olleh',
    requiredTokens: [],
    logicPatterns: _reversePatterns,
    concept: 'String logic',
  ),
  _CodingProblem(
    title: 'First Duplicate',
    prompt:
        'Write a program that finds the first duplicate number in an array. Print -1 if no duplicate exists.',
    sampleInput: '[2, 1, 3, 2, 5]',
    sampleOutput: '2',
    requiredTokens: ['-1'],
    logicPatterns: _duplicatePatterns,
    concept: 'Hash set logic',
  ),
  _CodingProblem(
    title: 'Balanced Brackets',
    prompt:
        'Write a program that checks whether brackets are balanced using a stack.',
    sampleInput: '{[()]}',
    sampleOutput: 'true',
    requiredTokens: [],
    logicPatterns: _stackPatterns,
    concept: 'Stack logic',
  ),
  _CodingProblem(
    title: 'Largest Number',
    prompt: 'Write a program that finds the largest number in an array.',
    sampleInput: '[4, 9, 1, 7]',
    sampleOutput: '9',
    requiredTokens: [],
    logicPatterns: _maxPatterns,
    concept: 'Array scan logic',
  ),
  _CodingProblem(
    title: 'Count Character Frequency',
    prompt:
        'Write a program that counts how many times each character appears in a string.',
    sampleInput: 'banana',
    sampleOutput: 'a=3',
    requiredTokens: [],
    logicPatterns: _countPatterns,
    concept: 'Frequency logic',
  ),
];
