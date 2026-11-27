import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:catchat/main.dart';
import 'package:catchat/features/auth/onboarding_screen.dart';
import 'package:catchat/features/navigation/app_shell.dart';

void main() {
  testWidgets('Bharat Chat launches with Splash Screen', (WidgetTester tester) async {
    await tester.pumpWidget(const BharatChatApp());
    expect(find.textContaining('Bharat', findRichText: true), findsWidgets);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Onboarding renders 3-step experience', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    expect(find.text('Private Conversations'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Connect Everywhere'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Stay Connected'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('Main App Shell renders all 5 global navigation tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: BcAppShell()));
    expect(find.text('Chats'), findsWidgets);
    expect(find.text('Updates'), findsOneWidget);
    expect(find.text('Communities'), findsOneWidget);
    expect(find.text('Calls'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
