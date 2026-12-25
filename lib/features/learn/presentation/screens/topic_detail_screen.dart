import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/math_topic.dart';
import '../../../../core/theme/app_theme.dart';

class TopicDetailScreen extends StatelessWidget {
  final MathTopic topic;

  const TopicDetailScreen({
    super.key,
    required this.topic,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(topic.name),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: AppColors.primaryBlue,
            labelColor: AppColors.primaryBlue,
            unselectedLabelColor: AppColors.secondaryText,
            tabs: [
              Tab(text: 'Concepts'),
              Tab(text: 'Lessons'),
              Tab(text: 'Practice'),
              Tab(text: 'Timed Mode'),
              Tab(text: 'Mistakes'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Concepts
            _ConceptsTab(topic: topic),

            // Tab 2: Lessons
            _LessonsTab(topic: topic),

            // Tab 3: Practice Questions
            _PracticeTab(topic: topic),

            // Tab 4: Timed Practice
            _TimedPracticeTab(topic: topic),

            // Tab 5: Mistake Revision
            _MistakesTab(topic: topic),
          ],
        ),
      ),
    );
  }
}

class _ConceptsTab extends StatelessWidget {
  final MathTopic topic;

  const _ConceptsTab({required this.topic});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Core Concepts & Rules',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        if (topic.concepts.isEmpty)
          const Text('No concepts added yet for this topic.')
        else
          ...topic.concepts.map(
            (concept) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_rounded, color: AppColors.successGreen, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        concept,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _LessonsTab extends StatelessWidget {
  final MathTopic topic;

  const _LessonsTab({required this.topic});

  @override
  Widget build(BuildContext context) {
    if (topic.lessons.isEmpty) {
      return const Center(child: Text('No lessons available yet.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: topic.lessons.length,
      itemBuilder: (context, index) {
        final lesson = topic.lessons[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            title: Text(
              '${index + 1}. ${lesson.title}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(lesson.content),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: topic.accentColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'FORMULA / RULE:',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.secondaryText),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            lesson.formula,
                            style: AppTheme.numericTextStyle.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: topic.accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Examples:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    ...lesson.examples.map(
                      (ex) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $ex', style: AppTheme.numericTextStyle),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PracticeTab extends StatelessWidget {
  final MathTopic topic;

  const _PracticeTab({required this.topic});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.quiz_rounded, size: 64, color: topic.accentColor),
          const SizedBox(height: 16),
          Text(
            'Untimed Practice',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Solve questions at your own pace with instant mistake explanations after every answer.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                context.push('/gameplay', extra: {'topic': topic.name, 'mode': 'practice'});
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: topic.accentColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Start Practice Session', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimedPracticeTab extends StatelessWidget {
  final MathTopic topic;

  const _TimedPracticeTab({required this.topic});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.timer_outlined, size: 64, color: AppColors.rewardGold),
          const SizedBox(height: 16),
          Text(
            '60-Second Timed Rush',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Test your calculation speed under time pressure! Answer as many questions as possible in 60s.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                context.push('/gameplay', extra: {'topic': topic.name, 'mode': 'timed'});
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.rewardGold,
                foregroundColor: AppColors.darkNavy,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Start Timed Mode', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

class _MistakesTab extends StatelessWidget {
  final MathTopic topic;

  const _MistakesTab({required this.topic});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.stars_rounded, size: 64, color: AppColors.successGreen),
          const SizedBox(height: 16),
          Text(
            'No Mistake History',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Great job! Questions you get wrong in practice will automatically appear here for quick revision.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }
}
