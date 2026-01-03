import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TranslationService extends Translations {
  static const Locale zhCN = Locale('zh', 'CN');
  static const Locale enUS = Locale('en', 'US');
  
  static const fallbackLocale = zhCN;
  
  @override
  Map<String, Map<String, String>> get keys => {
    'zh_CN': {
      // Home Page
      'app_title': '情感记录',
      'no_entry': '尚未记录',
      'recent_trend': '近期趋势',
      'record': '记录',
      
      // Input Page
      'input_title': '记录',
      'select_date': '选择日期',
      'continue': '继续',
      'saving': '保存中...',
      
      // Questions
      'q_did_she_initiate': '今天她主动找你了吗？',
      'q_did_you_initiate': '今天你主动了吗？',
      'q_reply_quality': '她的回复质量如何？',
      'q_reply_speed': '回复速度如何？',
      'q_did_meet': '今天有见面吗？',
      'q_physical_contact': '有亲密接触吗？',
      'q_your_effort': '今天你主动付出了吗？',
      'q_your_effort_type': '选择你的付出类型',
      'q_money_amount': '金钱金额 (¥)',
      'q_gift_name': '礼物名称',
      'q_other_effort': '其他类型的付出',
      'q_her_effort': '今天她付出了吗？',
      'q_her_effort_type': '选择她的付出类型',
      'q_her_money': '她的金钱金额 (¥)',
      'q_her_gift': '她的礼物名称',
      'q_her_other': '她的其他付出',
      'q_note': '写下一句备注吧',
      
      // Options
      'yes': '是的',
      'no': '没有',
      'met': '见面了',
      'had': '有',
      
      // Effort types
      'money': '💰 金钱',
      'gift': '🎁 礼物',
      'emotional': '💝 情绪价值',
      'other': '📝 其他',
      'amount_hint': '金额 (¥)',
      'gift_hint': '礼物名称',
      'other_hint': '其他描述',
      
      // Slider labels
      'very_good': '很好',
      'very_bad': '很差',
      'good': '不错',
      'okay': '一般',
      'poor': '较差',
      'bad': '很差',
      
      // Status labels
      'status_confess': '赶紧表白',
      'status_sweet': '甜蜜期',
      'status_watch': '观察期',
      'status_backup': '备胎预警',
      'status_simp': '舔狗期',
      'status_run': '赶紧跑',
      
      // Settings
      'settings': '设置',
      'language': '语言',
      'chinese': '中文',
      'english': 'English',
      
      // Input hints
      'enter_number': '输入数字',
      'enter_content': '输入内容',
    },
    'en_US': {
      // Home Page
      'app_title': 'Emotion Log',
      'no_entry': 'No Entry',
      'recent_trend': 'Recent Trend',
      'record': 'Record',
      
      // Input Page
      'input_title': 'Record',
      'select_date': 'Select Date',
      'continue': 'Continue',
      'saving': 'Saving...',
      
      // Questions
      'q_did_she_initiate': 'Did she reach out to you today?',
      'q_did_you_initiate': 'Did you initiate today?',
      'q_reply_quality': 'How was her reply quality?',
      'q_reply_speed': 'How fast did she reply?',
      'q_did_meet': 'Did you meet today?',
      'q_physical_contact': 'Any physical contact?',
      'q_your_effort': 'Did you make an effort today?',
      'q_your_effort_type': 'Select your effort type',
      'q_money_amount': 'Money Amount (\$)',
      'q_gift_name': 'Gift Name',
      'q_other_effort': 'Other type of effort',
      'q_her_effort': 'Did she make an effort today?',
      'q_her_effort_type': 'Select her effort type',
      'q_her_money': 'Her money amount (\$)',
      'q_her_gift': 'Her gift name',
      'q_her_other': 'Her other effort',
      'q_note': 'Write a note',
      
      // Options
      'yes': 'Yes',
      'no': 'No',
      'met': 'Yes',
      'had': 'Yes',
      
      // Effort types
      'money': '💰 Money',
      'gift': '🎁 Gift',
      'emotional': '💝 Emotional',
      'other': '📝 Other',
      'amount_hint': 'Amount (\$)',
      'gift_hint': 'Gift name',
      'other_hint': 'Other description',
      
      // Slider labels
      'very_good': 'Great',
      'very_bad': 'Poor',
      'good': 'Good',
      'okay': 'Okay',
      'poor': 'Poor',
      'bad': 'Bad',
      
      // Status labels
      'status_confess': 'Confess Now!',
      'status_sweet': 'Sweet Period',
      'status_watch': 'Watch Period',
      'status_backup': 'Backup Warning',
      'status_simp': 'Simp Alert',
      'status_run': 'Run Away!',
      
      // Settings
      'settings': 'Settings',
      'language': 'Language',
      'chinese': '中文',
      'english': 'English',
      
      // Input hints
      'enter_number': 'Enter number',
      'enter_content': 'Enter content',
    },
  };
}

/// Language controller to manage language state
class LanguageController extends GetxController {
  static LanguageController get to => Get.find();
  
  final _currentLocale = TranslationService.zhCN.obs;
  Locale get currentLocale => _currentLocale.value;
  
  bool get isChinese => _currentLocale.value.languageCode == 'zh';
  
  void switchToChinese() {
    _currentLocale.value = TranslationService.zhCN;
    Get.updateLocale(TranslationService.zhCN);
  }
  
  void switchToEnglish() {
    _currentLocale.value = TranslationService.enUS;
    Get.updateLocale(TranslationService.enUS);
  }
  
  void toggleLanguage() {
    if (isChinese) {
      switchToEnglish();
    } else {
      switchToChinese();
    }
  }
}

