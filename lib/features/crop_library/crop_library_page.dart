import 'package:flutter/material.dart';
import 'package:smart_gebere/features/crop_recommendation/crop_recommendation_page.dart';
import 'package:smart_gebere/features/harvest/data/harvest_models.dart';
import 'package:smart_gebere/features/harvest/data/harvest_repository.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class CropLibraryPage extends StatefulWidget {
  const CropLibraryPage({
    super.key,
    this.onCropSelected,
  });

  final void Function(String cropName, int durationDays)? onCropSelected;

  @override
  State<CropLibraryPage> createState() => _CropLibraryPageState();
}

class _CropLibraryPageState extends State<CropLibraryPage> {
  static const _green = Color(0xFF2E7D32);
  static const _pale = Color(0xFFF0F7E9);
  final _searchController = TextEditingController();
  late Stream<List<CropLibraryCrop>> _cropStream;
  String _category = 'All';
  String _query = '';

  static const _guideDetails = <_CropItem>[
    _CropItem(
      'Tomato',
      '🍅',
      'Fruits',
      75,
      94,
      'High yield',
      'Easy',
      'Hybrid Roma',
      'Start seeds indoors or in a nursery. Transplant after 4–6 weeks into rich, well-drained soil. Stake plants and water consistently at the base.',
    ),
    _CropItem(
      'Cucumber',
      '🥒',
      'Fruits',
      55,
      88,
      'Climbing',
      'Easy',
      'Marketmore',
      'Sow directly in warm soil near a trellis. Keep soil evenly moist and harvest regularly to encourage new fruit.',
    ),
    _CropItem(
      'Bell Pepper',
      '🫑',
      'Fruits',
      80,
      81,
      'Premium',
      'Medium',
      'California Wonder',
      'Raise seedlings in a warm nursery and transplant to a sunny bed. Keep plants evenly watered during flowering and fruit set.',
    ),
    _CropItem(
      'Lettuce',
      '🥬',
      'Leafy',
      40,
      76,
      'Fast',
      'Easy',
      'Butterhead',
      'Sow shallowly in fertile soil. Provide partial shade in hot weather and harvest outer leaves as they mature.',
    ),
    _CropItem(
      'Green Chili',
      '🌶️',
      'Spices',
      70,
      72,
      'Warm season',
      'Medium',
      'Local green chili',
      'Start in a nursery and transplant to a sunny, sheltered bed. Avoid waterlogging and pick regularly.',
    ),
    _CropItem(
      'Brinjal',
      '🍆',
      'Fruits',
      85,
      70,
      'Heat tolerant',
      'Medium',
      'Black Beauty',
      'Transplant sturdy seedlings into warm, fertile soil. Mulch to conserve moisture and monitor for pests.',
    ),
    _CropItem(
      'Kale',
      '🥬',
      'Leafy',
      60,
      68,
      'Cool season',
      'Easy',
      'Curly kale',
      'Sow in a nursery or directly into prepared beds. Keep moist and harvest the lower leaves first.',
    ),
    _CropItem(
      'Basil',
      '🌿',
      'Herbs',
      45,
      65,
      'Aromatic',
      'Easy',
      'Sweet basil',
      'Sow in a warm, sunny spot with good drainage. Pinch growing tips often to encourage bushy growth.',
    ),
    _CropItem(
      'Strawberry',
      '🍓',
      'Fruits',
      120,
      42,
      'Perennial',
      'Medium',
      'Festival',
      'Plant healthy runners in loose, compost-rich soil. Mulch beneath fruit and water consistently without wetting leaves.',
    ),
    _CropItem(
      'Spinach',
      '🥬',
      'Leafy',
      45,
      82,
      'Cool season',
      'Easy',
      'African spinach',
      'Sow in rows in fertile soil. Keep evenly moist and harvest young leaves frequently.',
    ),
    _CropItem(
      'Coriander',
      '🌿',
      'Herbs',
      35,
      78,
      'Quick growing',
      'Easy',
      'Local coriander',
      'Sow seeds directly in a sunny bed. Thin seedlings and harvest leaves before flowering.',
    ),
    _CropItem(
      'Ginger',
      '🫚',
      'Spices',
      240,
      61,
      'Shade tolerant',
      'Medium',
      'Local ginger',
      'Plant healthy rhizomes in loose, rich soil with partial shade. Keep moist and well mulched.',
    ),
  ];

  static const _categories = [
    'All',
    'Fruits',
    'Leafy',
    'Herbs',
    'Spices',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _cropStream = HarvestRepository.instance.watchCropLibrary();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_CropItem> _filtered(List<CropLibraryCrop> library) {
    final crops = library.map((crop) {
      final details = _guideDetails.where(
        (item) => item.name.toLowerCase() == crop.name.toLowerCase(),
      );
      if (details.isNotEmpty) {
        final item = details.first;
        return _CropItem(
          crop.name,
          crop.emoji,
          item.category,
          item.days,
          item.match,
          item.note,
          item.difficulty,
          item.variety,
          item.guide,
          isCustom: crop.isCustom,
        );
      }
      return _CropItem(
        crop.name,
        crop.emoji,
        'Other',
        0,
        0,
        'Custom crop',
        '—',
        crop.name,
        'This crop was added to your personal Crop Library.',
        isCustom: crop.isCustom,
      );
    }).toList();
    return crops.where((crop) {
      final matchesCategory = _category == 'All' || crop.category == _category;
      final matchesSearch =
          crop.name.toLowerCase().contains(_query.toLowerCase()) ||
              _cropName(crop).toLowerCase().contains(_query.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  String _cropName(_CropItem crop) => crop.isCustom
      ? crop.name
      : AppLocalizations.of(context).catalogText(crop.name);

  String _cropVariety(_CropItem crop) => crop.isCustom
      ? crop.variety
      : AppLocalizations.of(context).catalogText(crop.variety);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CropLibraryCrop>>(
      stream: _cropStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: _pale,
            body: SafeArea(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLocalizations.of(context).message(
                        'uiCouldNotLoadCropLibrary',
                        {'value0': snapshot.error},
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () => setState(() {
                        _cropStream =
                            HarvestRepository.instance.watchCropLibrary();
                      }),
                      child:
                          Text(AppLocalizations.of(context).message('retry')),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final libraryCrops = snapshot.data;
        if (libraryCrops == null) {
          return const Scaffold(
            backgroundColor: _pale,
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final crops = _filtered(libraryCrops);
        final recommendations = crops.take(4).toList();
        final more = crops.skip(4).toList();
        final topPick = crops.isEmpty
            ? null
            : crops.reduce((a, b) => a.match >= b.match ? a : b);

        return Scaffold(
          backgroundColor: _pale,
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width >= 1000
                      ? 1600
                      : double.infinity,
                ),
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          _header(libraryCrops.length),
                          const SizedBox(height: 22),
                          _searchField(),
                          const SizedBox(height: 16),
                          _categoryPicker(),
                          if (topPick != null) ...[
                            const SizedBox(height: 18),
                            _topPick(topPick),
                          ],
                          if (recommendations.isNotEmpty) ...[
                            const SizedBox(height: 26),
                            _sectionTitle(
                              AppLocalizations.of(context)
                                  .message('uiRecommendedForYou'),
                            ),
                            const SizedBox(height: 12),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: recommendations.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: MediaQuery.sizeOf(context)
                                            .width >=
                                        1200
                                    ? 4
                                    : MediaQuery.sizeOf(context).width >= 800
                                        ? 3
                                        : 2,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                                mainAxisExtent: 206,
                              ),
                              itemBuilder: (context, index) =>
                                  _cropCard(recommendations[index]),
                            ),
                          ],
                          if (more.isNotEmpty) ...[
                            const SizedBox(height: 26),
                            _sectionTitle(
                              AppLocalizations.of(context)
                                  .message('uiMoreCrops'),
                            ),
                            const SizedBox(height: 12),
                            _moreCrops(more),
                          ],
                          if (crops.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 60),
                              child: Center(
                                child: Text(
                                  AppLocalizations.of(context).message(
                                    'uiNoCropsFoundTryAnotherSearch',
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),
                          _infoNote(),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _header(int count) => Row(
        children: [
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            child: IconButton(
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back, color: _green, size: 26),
              padding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).message('cropLibrary'),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF205F2C),
                  ),
                ),
                Text(
                  AppLocalizations.of(context)
                      .message('uiCropsToExplore', {'value0': count}),
                  style:
                      const TextStyle(fontSize: 15, color: Color(0xFF70AC7D)),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            child: IconButton(
              tooltip:
                  AppLocalizations.of(context).message('uiCropRecommendations'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const CropRecommendationPage(),
                ),
              ),
              icon: const Icon(Icons.auto_awesome, color: _green),
            ),
          ),
        ],
      );

  Widget _searchField() => TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _query = value),
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).message('uiSearchCropName'),
          hintStyle: const TextStyle(
            color: Color(0xFF9CA5B3),
            fontWeight: FontWeight.w600,
          ),
          prefixIcon:
              const Icon(Icons.search, size: 26, color: Color(0xFF748091)),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                  icon: const Icon(Icons.close),
                ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 20),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: const BorderSide(color: Color(0xFFD8F4E2), width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: const BorderSide(color: Color(0xFF4A9A56), width: 1.5),
          ),
        ),
      );

  Widget _categoryPicker() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final category in _categories) ...[
              if (category != _categories.first) const SizedBox(width: 10),
              ChoiceChip(
                label: Text(_categoryLabel(category)),
                selected: _category == category,
                onSelected: (_) => setState(() => _category = category),
                showCheckmark: false,
                labelStyle: TextStyle(
                  color: _category == category ? Colors.white : _green,
                  fontWeight: FontWeight.w700,
                ),
                backgroundColor: Colors.white,
                selectedColor: _green,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                shape: const StadiumBorder(),
                side: BorderSide.none,
              ),
            ],
          ],
        ),
      );

  String _categoryLabel(String category) {
    final label = AppLocalizations.of(context).catalogText(category);
    switch (category) {
      case 'Fruits':
        return '🍅 $label';
      case 'Leafy':
        return '🥬 $label';
      case 'Herbs':
        return '🌿 $label';
      case 'Spices':
        return '🌶️ $label';
      case 'Other':
        return label;
      default:
        return AppLocalizations.of(context).catalogText('All');
    }
  }

  Widget _topPick(_CropItem crop) => InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: () => _showGuide(crop),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(23),
          decoration: BoxDecoration(
            color: _green,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context).message('uiTOPMATCHINTHISLIST'),
                style: const TextStyle(
                  color: Color(0xFFD6EBD8),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(crop.emoji, style: const TextStyle(fontSize: 43)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context).catalogText(
                            '${_cropName(crop)} — ${_cropVariety(crop)}',
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          AppLocalizations.of(context).message(
                            'uiMatchDayCycle',
                            {'value0': crop.match, 'value1': crop.days},
                          ),
                          style: const TextStyle(
                            color: Color(0xFFC5E1C8),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: Color(0xFF205F2C),
        ),
      );

  Widget _cropCard(_CropItem crop) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () => _showGuide(crop),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 66,
                  height: 66,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(23),
                  ),
                  child: Text(
                    crop.emoji,
                    style: const TextStyle(fontSize: 31),
                  ),
                ),
                const Spacer(),
                Text(
                  _cropName(crop),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF205F2C),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  AppLocalizations.of(context).message('uiDaysd8740f', {
                    'value0': crop.days,
                    'value1':
                        AppLocalizations.of(context).inlineText(crop.note),
                  }),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9CA5B3),
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _matchBadge(crop.match),
                    Flexible(
                      child: Text(
                        AppLocalizations.of(context)
                            .inlineText(crop.difficulty),
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF9CA5B3),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

  Widget _matchBadge(int match) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          AppLocalizations.of(context).inlineText('$match%'),
          style: const TextStyle(
            color: _green,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      );

  Widget _moreCrops(List<_CropItem> crops) => ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Material(
          color: Colors.white,
          child: Column(
            children: [
              for (var i = 0; i < crops.length; i++)
                InkWell(
                  onTap: () => _showGuide(crops[i]),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      border: i == crops.length - 1
                          ? null
                          : const Border(
                              bottom: BorderSide(color: Color(0xFFEAF4E9)),
                            ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            crops[i].emoji,
                            style: const TextStyle(fontSize: 27),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                crops[i].name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF205F2C),
                                ),
                              ),
                              Text(
                                AppLocalizations.of(context)
                                    .message('uiDaysMatch', {
                                  'value0': crops[i].days,
                                  'value1': crops[i].match,
                                }),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9CA5B3),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: Color(0xFFCAD0D8),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _infoNote() => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: const Color(0xFFFFE7A0)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context).inlineText('💡'),
              style: const TextStyle(fontSize: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                AppLocalizations.of(context).message(
                  'uiMatchScoresAreStarterEstimatesBasedOnCropGrowing',
                ),
                style: const TextStyle(
                  color: Color(0xFFB65F10),
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      );

  void _showGuide(_CropItem crop) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.fromLTRB(
          24,
          12,
          24,
          24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDE5DD),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Text(crop.emoji, style: const TextStyle(fontSize: 42)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _cropName(crop),
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: _green,
                          ),
                        ),
                        Text(
                          AppLocalizations.of(context).message(
                            'uiDayCycle',
                            {'value0': _cropVariety(crop), 'value1': crop.days},
                          ),
                          style: const TextStyle(color: Color(0xFF8A978D)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _matchBadge(crop.match),
                  const SizedBox(width: 8),
                  Text(
                    AppLocalizations.of(context)
                        .message('uiClimateMatchToGrow', {
                      'value0': AppLocalizations.of(context)
                          .inlineText(crop.difficulty),
                    }),
                    style:
                        const TextStyle(color: Color(0xFF77827A), fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                AppLocalizations.of(context).message('uiGrowingGuide'),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF205F2C),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context).inlineText(crop.guide),
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.55,
                  color: Color(0xFF5C665E),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    if (widget.onCropSelected != null) {
                      Navigator.of(this.context).pop();
                      widget.onCropSelected!(crop.name, crop.days);
                    }
                  },
                  icon: Icon(
                    widget.onCropSelected == null
                        ? Icons.check
                        : Icons.add_circle_outline,
                  ),
                  label: Text(
                    widget.onCropSelected == null
                        ? AppLocalizations.of(context).message('uiGotIt')
                        : AppLocalizations.of(context)
                            .message('uiUseCropInThisGreenhouse'),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: _green,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CropItem {
  const _CropItem(
    this.name,
    this.emoji,
    this.category,
    this.days,
    this.match,
    this.note,
    this.difficulty,
    this.variety,
    this.guide, {
    this.isCustom = false,
  });
  final String name;
  final String emoji;
  final String category;
  final int days;
  final int match;
  final String note;
  final String difficulty;
  final String variety;
  final String guide;
  final bool isCustom;
}
