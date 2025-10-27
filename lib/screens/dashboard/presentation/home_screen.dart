import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../../core/user_manager.dart';
import '../../courses/data/mock_course_repository.dart';
import '../application/dashboard_provider.dart';
import '../widgets/course_card.dart';
import '../widgets/suggestive_learning_card.dart';
import '../widgets/progress_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String firstName = '';
  bool _loadingName = true;

  @override
  void initState() {
    super.initState();
    _fetchFirstName();
  }

  Future<void> _fetchFirstName() async {
    final email = UserManager.getEmail();
    print('Logged in email: ${UserManager.getEmail()}');
    print('1️⃣ Logged in email: $email');  // Debug point 1


    if (email == null) return;

    try {
// Detect platform if needed, or hardcode for emulator
      final url = Uri.parse('http://10.0.2.2:8080/api/auth/firstName?email=$email');
      print('2️⃣ Request URL: $url'); // Debug point 2

      final response = await http.get(url);


      print('3️⃣ Response code: ${response.statusCode}'); // Debug point 3
      print('4️⃣ Response body: ${response.body}');       // Debug point 4

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          firstName = data['firstName'] ?? '';
          _loadingName = false;
        });
      } else {
        setState(() => _loadingName = false);
      }
    } catch (_) {
      setState(() => _loadingName = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: _loadingName
            ? const Text('Welcome 👋')
            : Text('Welcome, $firstName 👋'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Your courses', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              SizedBox(
                height: 260,
                child: FutureBuilder(
                  future: getMockEnrolledCourses(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Failed to load: ${snapshot.error}'));
                    }
                    final courses = snapshot.data ?? [];
                    if (courses.isEmpty) {
                      return Center(
                        child: Text('No enrolled courses yet',
                            style: theme.textTheme.bodyMedium),
                      );
                    }
                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: courses.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final c = courses[index];
                        return CourseCard(
                          width: 260,
                          title: c.title,
                          subtitle: c.description,
                          thumbnailUrl: c.thumbnailUrl,
                          progressPercent: c.progressPercent,
                          isLocked: c.isLocked,
                          onTap: () => context.push('/dashboard/courses/${c.id}'),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Text('Suggestive Learning', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              SuggestiveLearningCard(
                title: 'Continue where you left off',
                description:
                'Pick up your next module and keep your learning streak alive.',
                imageUrl: 'https://picsum.photos/seed/suggestive/800/400',
                onPressed: () async {
                  try {
                    final repo = MockCourseRepository();
                    final courses = await repo.getCourses();
                    if (courses.isEmpty) return;
                    final course = courses.first;
                    final module = course.modules.firstWhere(
                          (m) => !m.isLocked,
                      orElse: () => course.modules.first,
                    );
                    context.push('/dashboard/courses/${course.id}/module/${module.id}');
                  } catch (_) {}
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Test Your Skills', style: theme.textTheme.titleMedium),
                  TextButton(
                    onPressed: () => context.push('/dashboard/assessment'),
                    child: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: InkWell(
                  onTap: () => context.push('/dashboard/assessment'),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.quiz,
                            color: theme.colorScheme.onPrimaryContainer,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Take Assessments',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Evaluate your knowledge and earn certificates',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Keep progressing', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 6,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.6,
                ),
                itemBuilder: (context, index) {
                  return ProgressCard(
                    title: 'Module ${index + 1}',
                    progress: (index + 1) * 0.12 % 1.0,
                    onTap: () async {
                      try {
                        final repo = MockCourseRepository();
                        final courses = await repo.getCourses();
                        if (courses.isEmpty) return;
                        final course = courses[(index) % courses.length];
                        final module = course.modules.firstWhere(
                              (m) => !m.isLocked,
                          orElse: () => course.modules.first,
                        );
                        context.push('/dashboard/courses/${course.id}/module/${module.id}');
                      } catch (_) {}
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
