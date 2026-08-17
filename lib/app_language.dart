import 'package:flutter/foundation.dart';

class AppLanguage {
  static final ValueNotifier<String> selectedCode = ValueNotifier("en");

  static const Map<String, String> languageNames = {
    "en": "English",
    "hi": "हिंदी",
    "te": "తెలుగు",
  };

  static const Map<String, Map<String, String>> _text = {
    "en": {
      "language": "Language",
      "health_simple": "HEALTH INSURANCE,\nMADE SIMPLE",
      "protect_family": "Protect your\nfamily.",
      "fair_price": "Pay a fair price.",
      "compare_description":
      "Compare plans, coverage and premiums in one place.",
      "find_plan": "Find my plan",
      "search_plan": "Search insurer or plan",
      "featured_plans": "Featured plans",
      "cover": "Cover",
      "premium": "Premium",
      "view": "View",
      "my_proposals": "My Proposals",
      "profile": "Profile",
      "compare_plans": "Compare Plans",
      "plan_details": "Plan Details",
      "agent_dashboard": "Agent Dashboard",
      "admin_dashboard": "Admin Dashboard",
      "assigned": "Assigned",
      "follow_ups": "Follow-ups",
      "contacted": "Contacted",
      "view_agents": "View Agents",
      "assign_agent": "Assign Agent",
      "not_assigned": "Not Assigned",
      "select_agent": "Select Agent",
      "logout": "Logout",
    },
    "hi": {
      "language": "भाषा",
      "health_simple": "स्वास्थ्य बीमा,\nआसान तरीके से",
      "protect_family": "अपने परिवार को\nसुरक्षित रखें।",
      "fair_price": "उचित कीमत पर।",
      "compare_description":
      "एक जगह पर प्लान, कवरेज और प्रीमियम की तुलना करें।",
      "find_plan": "मेरा प्लान खोजें",
      "search_plan": "कंपनी या प्लान खोजें",
      "featured_plans": "मुख्य प्लान",
      "cover": "कवरेज",
      "premium": "प्रीमियम",
      "view": "देखें",
      "my_proposals": "मेरे प्रस्ताव",
      "profile": "प्रोफाइल",
      "compare_plans": "प्लान तुलना",
      "plan_details": "प्लान विवरण",
      "agent_dashboard": "एजेंट डैशबोर्ड",
      "admin_dashboard": "एडमिन डैशबोर्ड",
      "assigned": "असाइन किए गए",
      "follow_ups": "फॉलो-अप",
      "contacted": "संपर्क किया गया",
      "view_agents": "एजेंट देखें",
      "assign_agent": "एजेंट असाइन करें",
      "not_assigned": "असाइन नहीं है",
      "select_agent": "एजेंट चुनें",
      "logout": "लॉग आउट",
    },
    "te": {
      "language": "భాష",
      "health_simple": "హెల్త్ ఇన్సూరెన్స్,\nసులభంగా",
      "protect_family": "మీ కుటుంబాన్ని\nరక్షించండి.",
      "fair_price": "సరైన ధరకు.",
      "compare_description":
      "ప్లాన్లు, కవరేజ్ మరియు ప్రీమియంలను ఒకే చోట పోల్చండి.",
      "find_plan": "నా ప్లాన్ కనుగొనండి",
      "search_plan": "కంపెనీ లేదా ప్లాన్ వెతకండి",
      "featured_plans": "ముఖ్యమైన ప్లాన్లు",
      "cover": "కవరేజ్",
      "premium": "ప్రీమియం",
      "view": "చూడండి",
      "my_proposals": "నా ప్రతిపాదనలు",
      "profile": "ప్రొఫైల్",
      "compare_plans": "ప్లాన్ల పోలిక",
      "plan_details": "ప్లాన్ వివరాలు",
      "agent_dashboard": "ఏజెంట్ డాష్‌బోర్డ్",
      "admin_dashboard": "అడ్మిన్ డాష్‌బోర్డ్",
      "assigned": "కేటాయించబడినవి",
      "follow_ups": "ఫాలో-అప్స్",
      "contacted": "సంప్రదించారు",
      "view_agents": "ఏజెంట్లను చూడండి",
      "assign_agent": "ఏజెంట్‌ను కేటాయించండి",
      "not_assigned": "కేటాయించలేదు",
      "select_agent": "ఏజెంట్‌ను ఎంచుకోండి",
      "logout": "లాగ్ అవుట్",
    },
  };

  static String text(String key) {
    return _text[selectedCode.value]?[key] ??
        _text["en"]?[key] ??
        key;
  }
}