import 'package:flutter/material.dart';
import 'package:sundaymath/google_sheet_API.dart';
import 'package:sundaymath/pages/mainPage.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initGSheet();
  await fetchQuestionsFromSheet();

  runApp(ZoologyAPP());
}
