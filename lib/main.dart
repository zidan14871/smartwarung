import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth/login_page.dart';
import 'admin/admin_home.dart';
import 'customer/customer_home.dart';

Future<void> main() async {
  // WAJIB sebelum init async
  WidgetsFlutterBinding.ensureInitialized();

  // INIT SUPABASE
  await Supabase.initialize(
    url: 'https://dbhtlrhfcbzqemwdnswz.supabase.co', // GANTI
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRiaHRscmhmY2J6cWVtd2Ruc3d6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc2MTE3NDIsImV4cCI6MjA4MzE4Nzc0Mn0.1QpFQ1ocf_UT_wikvcuNzujL6iJ2LSSLC8KE18ekW-c', // GANTI
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartWarung',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const AuthWrapper(),
    );
  }
}

///
/// AUTH WRAPPER
/// Mengecek session login Supabase
///
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final session = supabase.auth.currentSession;

    // JIKA BELUM LOGIN
    if (session == null) {
      return const LoginPage();
    }

    // JIKA SUDAH LOGIN → CEK ROLE
    return FutureBuilder(
      future: supabase
          .from('profiles')
          .select('role')
          .eq('id', session.user.id)
          .single(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

      final data = snapshot.data as Map<String, dynamic>;
      final role = data['role'];

        if (role == 'admin') {
          return const AdminHome();
        } else {
          return const CustomerHome();
        }
      },
    );
  }
}
