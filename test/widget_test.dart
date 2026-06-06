import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/src/pigeon/mocks.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:scrambitflutter2/app.dart';
import 'package:scrambitflutter2/blocs/lounge_cubit/lounge_cubit.dart';
import 'package:scrambitflutter2/blocs/room_cubit/room_cubit.dart';
import 'package:scrambitflutter2/blocs/user_cubit/user_cubit.dart';

Widget buildTestApp() {
  return MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => UserCubit()),
      BlocProvider(create: (_) => LoungeCubit()),
      BlocProvider(create: (_) => RoomCubit()),
    ],
    child: ChessApp(),
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });

  testWidgets('Registration screen renders with correct title', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pump();

    expect(find.text('Welcome to chess'), findsOneWidget);
  });

  testWidgets('Registration screen has a Register button', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pump();

    expect(find.text('Register'), findsOneWidget);
  });

  testWidgets('Registration screen has a username input field', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pump();

    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('App title is Scrambit Flutter 2', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pump();

    final MaterialApp app = tester.widget(find.byType(MaterialApp));
    expect(app.title, 'Scrambit Flutter 2');
  });
}
