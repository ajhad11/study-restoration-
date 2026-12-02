import 'package:flutter_test/flutter_test.dart';
import 'package:bildtrack/main.dart';
import 'package:bildtrack/data/repositories/buildtrack_repository.dart';
import 'package:bildtrack/features/auth/cubit/auth_cubit.dart';

void main() {
  testWidgets('BuildTrack initial launch renders splash screen with brand title and tagline', (WidgetTester tester) async {
    final repo = BuildTrackRepository();
    final authCubit = AuthCubit(repo);

    await tester.pumpWidget(BuildTrackApp(authCubit: authCubit));

    // Verify Brand Name and Tagline
    expect(find.text('BuildTrack'), findsOneWidget);
    expect(find.text('Manage Projects. Track Every Rupee.'), findsOneWidget);

    // Advance time past the splash delay to trigger session check
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 200));

    // Navigates to Login
    expect(find.text('Sign In to BuildTrack'), findsOneWidget);
  });
}
