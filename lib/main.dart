import 'package:flutter/material.dart';
import 'package:social_media_app/app.dart';
import 'package:social_media_app/core/constants/app_constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    publishableKey: AppConstants.supabasePublishableKey,
  );
  runApp(const SocialMediaApp());
}
