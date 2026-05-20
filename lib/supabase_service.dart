import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: 'https://uutkulivqlcsxquxmlok.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InV1dGt1bGl2cWxjc3hxdXhtbG9rIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg4NjY3NjcsImV4cCI6MjA5NDQ0Mjc2N30.u83-E-LRUbHGnq_hYYLXvxqng3wcODtdLKtQu5Yaw4g',
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}