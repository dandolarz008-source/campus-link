import 'package:flutter/material.dart';

abstract final class ClColors {
  static const bg = Color(0xFF05070F);
  static const navy = Color(0xFF0A1128);
  static const surface = Color(0xFF121A35);
  static const line = Color(0xFF2A3659);
  static const cyan = Color(0xFF22E4FF);
  static const purple = Color(0xFF7C5CFF);
  static const lilac = Color(0xFFB7A6FF);
  static const text = Color(0xFFEEF4FF);
  static const muted = Color(0xFF9AA8C7);
  static const success = Color(0xFF3EE6A4);
  static const warning = Color(0xFFFFC65C);
  static const error = Color(0xFFFF6B81);
}
abstract final class ClSpace { static const xs=4.0, sm=8.0, md=12.0, lg=16.0, xl=24.0, xxl=32.0; }
abstract final class ClRadius { static const control=14.0, row=16.0, card=20.0; }
abstract final class ClSize { static const touch=48.0, orbMobile=200.0, orbDesktop=260.0, sidebar=220.0; }
abstract final class ClMotion {
  static const fast=Duration(milliseconds:150), base=Duration(milliseconds:250), pulse=Duration(milliseconds:2400);
  static const curve=Curves.easeOutCubic;
}
abstract final class ClType {
  static const display=TextStyle(fontFamily:'SpaceGrotesk',fontSize:34,height:40/34,fontWeight:FontWeight.w700);
  static const title=TextStyle(fontFamily:'SpaceGrotesk',fontSize:24,height:30/24,fontWeight:FontWeight.w700);
  static const body=TextStyle(fontFamily:'Inter',fontSize:15,height:22/15);
  static const caption=TextStyle(fontFamily:'Inter',fontSize:12,height:16/12);
}
