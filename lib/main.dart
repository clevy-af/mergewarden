import 'dart:async';
import 'dart:ui_web';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:mergewarden/utils/colors.dart';
import 'package:mergewarden/utils/hive_provider.dart';
import 'package:mergewarden/utils/strings.dart';
import 'package:mergewarden/view/home.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_web_plugins/url_strategy.dart'; // Built into Flutter SDK

import 'package:web/web.dart' as web;


void main() async{

    runZonedGuarded(() async {
      WidgetsFlutterBinding.ensureInitialized();
      usePathUrlStrategy();
      // 1. Runtime widget errors: show a small inline fallback box, NOT a full MaterialApp
      ErrorWidget.builder = (FlutterErrorDetails details) {
        var data = 'Error:\n${details.exceptionAsString()}\n\n'
                  'Library: ${details.library}\n'
                  'Context: ${details.context}\n\n'
                  '${details.stack?.toString() ?? ""}';
        return Material(
          color: cRed,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: cCreme),
          ),
          child: Container(
            height: 200,
            alignment: AlignmentGeometry.center,
            width: 200,margin: const EdgeInsets.all(8.0),
            child: SingleChildScrollView(
              child: SelectableText(
                data,
                onTap: () => Clipboard.setData(ClipboardData(text: data)),
                style: const TextStyle(
                  color: cFillBackground,
                  fontSize: 12,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        );
      };

      // 2. Startup errors: ONLY triggers if _initializeApp() throws before runApp()
      try {
        await Hive.initFlutter();
        HiveProvider.appBox=await Hive.openBox('app');
        HiveProvider.goals=await Hive.openBox('goals');
        HiveProvider.session=await Hive.openBox('session');
        await HiveProvider.session.clear();
        await HiveProvider.appBox.put('type', 'items');
        runApp(const MyApp());
      } catch (error, stackTrace) {
        runApp(
          _StartupErrorApp(
            errorMessage: error.toString(),
            stackTrace: stackTrace.toString(),
          ),
        );
      }
    }, (error, stackTrace) {
      // Async runtime errors: log silently instead of replacing the running app
      debugPrint('Runtime async error: $error\n$stackTrace');
    });


}
class _StartupErrorApp extends StatelessWidget {
  final String errorMessage;
  final String? stackTrace;

  const _StartupErrorApp({
    required this.errorMessage,
    this.stackTrace,
  });

  Future<void> _contactSupport() async {
    final subject = Uri.encodeComponent('Merge Warden Load Error');
    final body = Uri.encodeComponent(
      'Hi, Merge Warden failed to load.\n\nError:\n$errorMessage'
          '${stackTrace != null ? '\n\nStack:\n$stackTrace' : ''}',
    );
    web.window.open('mailto:$sDeveloperEmail?subject=$subject&body=$body');

  }

  @override
  Widget build(BuildContext context) {
    final reportText = 'Error: $errorMessage'
        '${stackTrace != null ? '\n\n$stackTrace' : ''}';

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: cCreme,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              margin: const EdgeInsets.all(8),
              color: cRed,
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Merge Warden Couldn’t Load',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Something interrupted startup on this browser.',
                      style: TextStyle(color: Colors.black, fontSize: 14,),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      constraints: const BoxConstraints(maxHeight: 160),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          errorMessage,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            color: cRed,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                          side: BorderSide(color: cCreme)
                      ),onPressed: _contactSupport,
                      icon: const Icon(Icons.email_outlined,color: Colors.white,),
                      label: const Text('Contact Developer',style: TextStyle(color: Colors.white),),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: cCreme)
                      ),
                      onPressed: () => Clipboard.setData(ClipboardData(text: reportText)),
                      icon: const Icon(Icons.copy,color: Colors.white,),
                      label: const Text('Copy Error Details',style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    // print(MediaQuery.of(context).size.width);
    return MaterialApp(
      title: 'Merge Warden',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: cBackground),
      ),
      // home: const Dashboard(),
      onGenerateRoute: (settings) {
        return MaterialPageRoute(builder: (context) {
          var page = urlStrategy?.getPath();
          // print(page);
          return Dashboard(page: page=="/"?null:page?.split('/').lastOrNull,);
        });
      },
    );
  }
}