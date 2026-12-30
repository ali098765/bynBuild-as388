import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/home_screen.dart';
const teal=Color(0xFF0F8B8D), pale=Color(0xFFE3F6F5), orange=Color(0xFFF2A65A);
void main(){WidgetsFlutterBinding.ensureInitialized();runApp(const FeirouzApp());}
class FeirouzApp extends StatelessWidget {const FeirouzApp({super.key});@override Widget build(BuildContext context)=>MaterialApp(title:'فيروز إسلامية',debugShowCheckedModeBanner:false,locale:const Locale('ar'),supportedLocales:const [Locale('ar')],localizationsDelegates:GlobalMaterialLocalizations.delegates,theme:ThemeData(colorScheme:ColorScheme.fromSeed(seedColor:teal,primary:teal,secondary:orange),scaffoldBackgroundColor:const Color(0xFFF7FBFB),useMaterial3:true,appBarTheme:const AppBarTheme(backgroundColor:Color(0xFFF7FBFB),foregroundColor:Color(0xFF173D3E),centerTitle:true)),home:const Directionality(textDirection:TextDirection.rtl,child:HomeScreen()));}
