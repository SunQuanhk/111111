import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  // Localized strings
  String get communityHub => locale.languageCode == 'en' ? 'Community Hub' : '社区中心';
  String get adhd => locale.languageCode == 'en' ? 'ADHD' : 'ADHD';
  String get search => locale.languageCode == 'en' ? 'Search' : '搜索';
  String get searchInCommunity => locale.languageCode == 'en' ? 'Search in community' : '在社区中搜索';
  String get notifications => locale.languageCode == 'en' ? 'Notifications' : '通知';
  String get noNotifications => locale.languageCode == 'en' ? 'No notifications' : '没有通知';
  String get starAuthor => locale.languageCode == 'en' ? 'Star Author' : '给作者点赞';
  String get members => locale.languageCode == 'en' ? 'members' : '成员';
  String get cancel => locale.languageCode == 'en' ? 'Cancel' : '取消';
  String get enter => locale.languageCode == 'en' ? 'Enter' : '进入';
  String get whatsOnYourMind => locale.languageCode == 'en' ? "What's on your mind?" : '你在想什么？';
  String get post => locale.languageCode == 'en' ? 'Post' : '发布';
  String get updateHeadImage => locale.languageCode == 'en' ? 'Update Head Image' : '更新头像图片';
  String get edit => locale.languageCode == 'en' ? 'Edit' : '编辑';
  String get delete => locale.languageCode == 'en' ? 'Delete' : '删除';
  String get save => locale.languageCode == 'en' ? 'Save' : '保存';
  String get writeComment => locale.languageCode == 'en' ? 'Write a comment...' : '写评论...';
  String get signIn => locale.languageCode == 'en' ? 'Sign In' : '登录';
  String get signUp => locale.languageCode == 'en' ? 'Sign Up' : '注册';
  String get email => locale.languageCode == 'en' ? 'Email' : '电子邮件';
  String get password => locale.languageCode == 'en' ? 'Password' : '密码';
  String get displayName => locale.languageCode == 'en' ? 'Display Name' : '显示名称';
  String get createAccount => locale.languageCode == 'en' ? 'Create Account' : '创建账户';
  String get signInWithGoogle => locale.languageCode == 'en' ? 'Sign in with Google' : '使用Google登录';
  String get alreadyHaveAccount => locale.languageCode == 'en' ? 'Already have an account? Sign in' : '已有账户？登录';
  String get dontHaveAccount => locale.languageCode == 'en' ? "Don't have an account? Sign up" : '没有账户？注册';
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'zh'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
