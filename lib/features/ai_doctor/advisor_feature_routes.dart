import 'package:flutter/material.dart';
import 'package:smart_gebere/Disease_page/DiseaseDetection.dart' as disease;
import 'package:smart_gebere/features/ai_doctor/widgets/advisor_welcome.dart';
import 'package:smart_gebere/features/crop_library/crop_library_page.dart';
import 'package:smart_gebere/features/crop_recommendation/crop_recommendation_page.dart';
import 'package:smart_gebere/features/farm_profile/farm_profile_page.dart';
import 'package:smart_gebere/features/farm_records/farm_records_page.dart';
import 'package:smart_gebere/features/field_mapping/field_mapping_page.dart';
import 'package:smart_gebere/features/finance/finance_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_designer_module.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/my_greenhouses_page.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart';
import 'package:smart_gebere/features/harvest/harvest_calendar_page.dart';
import 'package:smart_gebere/features/harvest/log_harvest_page.dart';
import 'package:smart_gebere/features/knowledge_base/knowledge_base_page.dart';
import 'package:smart_gebere/features/market_prices/market_prices_page.dart';
import 'package:smart_gebere/features/weather_advisor/weather_advisor_page.dart';
import 'package:smart_gebere/features/yield_prediction/yield_prediction_page.dart';

Widget? advisorFeaturePage(AdvisorTool tool, {String? ownerUid}) =>
    switch (tool) {
      AdvisorTool.cropHealth => null,
      AdvisorTool.greenhouse => GreenhouseDesignerModule(ownerUid: ownerUid),
      AdvisorTool.irrigation => const FertilizerMixCalculatorPage(),
      AdvisorTool.disease => const disease.ImageAnalyzer(),
      AdvisorTool.yieldAdvice => const YieldPredictionPage(),
      AdvisorTool.weather => const WeatherAdvisorPage(),
      AdvisorTool.crops => const CropLibraryPage(),
      AdvisorTool.prices => const MarketPricesPage(),
      AdvisorTool.knowledge => const KnowledgeBasePage(),
      AdvisorTool.fieldMap => const FieldMappingPage(),
      AdvisorTool.harvestCalendar => const HarvestCalendarPage(),
      AdvisorTool.logHarvest => const LogHarvestPage(),
      AdvisorTool.income => const IncomeTrackerPage(),
      AdvisorTool.costs => const CostAnalysisPage(),
      AdvisorTool.farmProfile => const FarmProfilePage(),
      AdvisorTool.cropAdvisor => const CropRecommendationPage(),
      AdvisorTool.myGreenhouses => MyGreenhousesPage.forOwner(ownerUid),
      AdvisorTool.farmRecords => const FarmRecordsPage(),
    };
String advisorToolLabel(AdvisorTool tool) => switch (tool) {
      AdvisorTool.cropHealth => 'Photo health diagnosis',
      AdvisorTool.greenhouse => 'Greenhouse Designer',
      AdvisorTool.irrigation => 'Irrigation & Mix Calculator',
      AdvisorTool.disease => 'Scan Disease',
      AdvisorTool.yieldAdvice => 'Yield Prediction',
      AdvisorTool.weather => 'Weather Advisor',
      AdvisorTool.crops => 'Crop Library',
      AdvisorTool.prices => 'Market Prices',
      AdvisorTool.knowledge => 'Knowledge',
      AdvisorTool.fieldMap => 'Field Map',
      AdvisorTool.harvestCalendar => 'Harvest Calendar',
      AdvisorTool.logHarvest => 'Log Harvest',
      AdvisorTool.income => 'Income Tracker',
      AdvisorTool.costs => 'Cost Analysis',
      AdvisorTool.farmProfile => 'Farm Profile',
      AdvisorTool.cropAdvisor => 'Crop Advisor',
      AdvisorTool.myGreenhouses => 'My Greenhouses',
      AdvisorTool.farmRecords => 'Farm Records',
    };
IconData advisorToolIcon(AdvisorTool tool) => switch (tool) {
      AdvisorTool.cropHealth ||
      AdvisorTool.disease =>
        Icons.document_scanner_outlined,
      AdvisorTool.greenhouse => Icons.house_outlined,
      AdvisorTool.irrigation => Icons.water_drop_outlined,
      AdvisorTool.yieldAdvice => Icons.bar_chart,
      AdvisorTool.weather => Icons.cloud_outlined,
      AdvisorTool.crops || AdvisorTool.knowledge => Icons.menu_book_outlined,
      AdvisorTool.prices ||
      AdvisorTool.income ||
      AdvisorTool.costs =>
        Icons.trending_up,
      AdvisorTool.fieldMap => Icons.map_outlined,
      AdvisorTool.harvestCalendar => Icons.calendar_month_outlined,
      AdvisorTool.logHarvest => Icons.agriculture_outlined,
      AdvisorTool.farmProfile => Icons.badge_outlined,
      AdvisorTool.cropAdvisor => Icons.lightbulb_outline,
      AdvisorTool.myGreenhouses => Icons.home_work_outlined,
      AdvisorTool.farmRecords => Icons.assignment_outlined,
    };
