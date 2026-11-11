import '../../../core/models/knowledge_article.dart';

/// Source-controlled articles available even when Firestore is unavailable.
class SriLankaKnowledgeArticles {
  SriLankaKnowledgeArticles._();

  static final _publishedAt = DateTime.utc(2026);

  static List<KnowledgeArticle> get all => [
        _article(
          id: 'tomato-cultivation-sri-lanka',
          title: 'Tomato Cultivation in Sri Lanka',
          summary:
              'Choose a locally suitable variety, keep beds well drained, and manage water evenly through flowering and fruiting.',
          category: ArticleCategory.cropGuide,
          tags: ['SriLanka', 'Tomato', 'CropGuide', 'Greenhouse'],
          featured: true,
          content: '''
## Before planting
Tomato is grown across many Sri Lankan farming areas, though suitability varies by elevation and climate. Select a variety recommended for your area and season through the Department of Agriculture (DOA) or a local agriculture instructor. Use healthy seedlings and a sunny site with well-drained soil.

## Crop care
Prepare raised beds or drains where heavy rain can leave water standing. Add mature compost or other well-decomposed organic matter. Water near the root zone and keep moisture reasonably even; a sudden change from dry soil to excess water can contribute to fruit cracking. Support plants and remove weeds without damaging shallow roots.

Inspect leaves, stems and fruit regularly. Remove diseased plant material and avoid handling healthy plants after working with affected plants. Ask a local extension officer to confirm unusual symptoms. Follow current DOA guidance for variety, fertilizer and any crop-protection product.

Source: [DOA HORDI Tomato Guide](https://doa.gov.lk/hordi-crop-tomato/).
''',
        ),
        _article(
          id: 'fall-armyworm',
          title: 'Managing Fall Armyworm in Maize in Sri Lanka',
          summary:
              'Scout maize early, recognize fresh whorl damage, and combine field hygiene with locally recommended integrated pest management.',
          category: ArticleCategory.pestControl,
          tags: ['SriLanka', 'Maize', 'FallArmyworm', 'PestControl'],
          featured: true,
          content: '''
## Scout and identify
Check maize regularly, especially young plants. Look for ragged leaf holes, fresh frass in the whorl and larvae sheltered between tightly rolled leaves. Similar damage can have other causes, so confirm the pest before taking action.

## Reduce crop risk
Keep a regular scouting record, remove volunteer maize and manage crop residues after harvest. Encourage beneficial organisms and use locally suitable cultural and biological controls as part of integrated pest management (IPM). Avoid unnecessary broad-spectrum spraying, which can harm beneficial insects.

If damage is increasing, contact the nearest DOA extension officer for current local advice. Use a pesticide only when it is registered for the crop and pest, and follow its label, protective-equipment instructions and pre-harvest interval.

Source: [DOA guidance and crop services](https://doa.gov.lk/).
''',
        ),
        _article(
          id: 'capsicum-protected-cultivation',
          title: 'Capsicum Cultivation Under Protected Conditions',
          summary:
              'Use clean planting material, airflow, drainage and regular scouting to manage capsicum in a greenhouse or rain shelter.',
          category: ArticleCategory.cropGuide,
          tags: ['SriLanka', 'Capsicum', 'Greenhouse', 'CropGuide'],
          featured: true,
          content: '''
## Set up the crop
Capsicum is an established Sri Lankan vegetable crop. Choose a variety recommended for the intended area and production system. Start with healthy seedlings and a clean, well-drained growing bed or suitable growing medium. Protected cultivation can reduce direct rain exposure, but it does not remove the need to manage heat, humidity and pests.

## Daily management
Ventilate the structure when conditions allow, avoid waterlogging and direct irrigation toward the root zone. Train and support plants without constricting stems. Check the undersides of leaves for whiteflies, mites and aphids, and remove weeds and old crop material that can host pests.

Use soil-test and local DOA recommendations for nutrition. Consult an extension officer for area-specific varieties and pest advice; do not rely on a generic fertilizer schedule.

Source: [DOA HORDI Capsicum Guide](https://doa.gov.lk/hordi-crop-capsicum/).
''',
        ),
        _article(
          id: 'cucumber-greenhouse-guide',
          title: 'Cucumber Growing Guide for Greenhouse Farmers',
          summary:
              'Plan trellising, airflow and steady root-zone moisture for cucumbers grown under protected cultivation.',
          category: ArticleCategory.cropGuide,
          tags: ['SriLanka', 'Cucumber', 'Greenhouse', 'CropGuide'],
          content: '''
## Planting
Cucumber can be grown in several Sri Lankan zones, with suitable timing varying by area and rainfall. Select a locally recommended variety and use healthy seed. Prepare a fertile, well-drained bed; cucumber is sensitive to prolonged waterlogging.

## Protected crop care
Train vines on clean supports to improve access for inspection and harvest. Provide ventilation to reduce excessive humidity around leaves. Water consistently at the base of plants and check that drains remain clear, especially during wet weather. Mulch can reduce soil splash and weeds when used appropriately.

Inspect plants for whiteflies, aphids, leaf damage and powdery or downy mildew symptoms. Remove affected crop debris and seek DOA advice before applying any crop-protection product.

Source: [DOA HORDI Cucumber Guide](https://doa.gov.lk/hordi-crop-cucumber/).
''',
        ),
        _article(
          id: 'lettuce-cultivation-basics',
          title: 'Lettuce Cultivation Basics for Sri Lankan Growers',
          summary:
              'Choose a locally suitable lettuce variety and protect tender leaves from heat, standing water and contamination.',
          category: ArticleCategory.cropGuide,
          tags: ['SriLanka', 'Lettuce', 'Vegetables', 'CropGuide'],
          content: '''
## Choose a suitable site
Lettuce quality is sensitive to heat and moisture stress. Ask a local agriculture instructor which varieties and planting periods suit your elevation and season. Use clean seed or seedlings and a growing bed with reliable drainage.

## Crop care
Keep the root zone evenly moist without leaving beds saturated. In warmer locations, use appropriate shade or protected cultivation and maintain airflow. Keep leaves away from muddy splash, remove weeds and inspect plants for chewing pests and soft rot.

Harvest with clean tools and clean hands. Cool and shade harvested leaves promptly, and keep them separate from soil, chemicals and animal areas. For local variety and nutrition advice, consult DOA horticultural guidance.

Source: [DOA HORDI crop resources](https://doa.gov.lk/hordi-crops/).
''',
        ),
        _article(
          id: 'chilli-cultivation-sri-lanka',
          title: 'Chilli Cultivation Guide for Sri Lanka',
          summary:
              'Match chilli variety and planting time to local conditions, with attention to drainage, weeds and early pest scouting.',
          category: ArticleCategory.cropGuide,
          tags: ['SriLanka', 'Chilli', 'CropGuide', 'PestControl'],
          content: '''
## Start with local recommendations
Chilli is grown in Sri Lanka under different rainfall and irrigation conditions. Select a DOA-recommended variety for your area and season, and begin with healthy planting material. A sunny site with fertile, well-drained soil helps avoid prolonged root stress.

## Manage the crop
Keep the crop free of weeds while plants establish. Provide water according to soil moisture and rainfall rather than a fixed calendar. Scout frequently for aphids, thrips and leaf-curl symptoms. Remove badly affected plants when advised and avoid moving pests between plots on tools or hands.

Use current local fertilizer and plant-protection advice. Follow product labels and do not apply pesticides near harvest unless the label permits it.

Source: [DOA chilli cultivation resources](https://doa.gov.lk/naicc-publications-agriculture-leaflets/).
''',
        ),
        _article(
          id: 'brinjal-cultivation-sri-lanka',
          title: 'Brinjal Cultivation Guide for Sri Lanka',
          summary:
              'Select locally recommended brinjal varieties and use rotation, drainage and regular pest checks to keep plants healthy.',
          category: ArticleCategory.cropGuide,
          tags: ['SriLanka', 'Brinjal', 'CropGuide', 'Vegetables'],
          content: '''
## Establishment
Choose a variety suited to the local area and market. Use healthy seedlings and prepare a bed that drains freely during heavy rain. Avoid planting brinjal repeatedly in the same ground where related crops have recently had serious disease problems.

## Crop care
Keep the plot weed-managed and inspect new growth, leaves and fruit for damage. Remove fallen or badly damaged fruit and dispose of diseased material safely. Use clean tools and avoid moving from affected plants to healthy plants without cleaning hands and equipment.

For pest identification and locally approved controls, consult the DOA or a local agriculture instructor. Follow label directions for any crop-protection product.

Source: [DOA HORDI crop resources](https://doa.gov.lk/hordi-crops/).
''',
        ),
        _article(
          id: 'whitefly-greenhouse-control',
          title: 'Whitefly Control in Greenhouse Crops',
          summary:
              'Monitor leaf undersides and use exclusion, sanitation and beneficial-insect-aware IPM before considering pesticides.',
          category: ArticleCategory.pestControl,
          tags: ['SriLanka', 'Greenhouse', 'Whitefly', 'PestControl'],
          featured: true,
          content: '''
## Early detection
Inspect the undersides of young leaves on capsicum, tomato and other susceptible crops. Whiteflies may fly up when plants are disturbed; their immature stages remain attached to leaves. Yellow sticky cards can help monitor flying adults, but traps also catch beneficial insects and should be used thoughtfully.

## Integrated management
Keep doors, vents and screens maintained where practical. Remove heavily infested crop residues and weeds, and inspect incoming seedlings. Preserve beneficial insects and avoid routine broad-spectrum sprays.

If the problem persists, confirm identification and seek current DOA advice. Use only a registered product for the crop and pest, following the label and harvest restrictions.

Source: [DOA/Safe and Appropriate Use project](https://safe.doa.gov.lk/).
''',
        ),
        _article(
          id: 'aphid-management-vegetables',
          title: 'Aphid Management for Vegetable Crops',
          summary:
              'Check tender growth for aphids, protect beneficial insects and respond early with locally appropriate IPM.',
          category: ArticleCategory.pestControl,
          tags: ['SriLanka', 'Aphids', 'Vegetables', 'PestControl'],
          content: '''
## What to inspect
Aphids gather on tender shoots and the undersides of leaves. Look for clusters of small soft-bodied insects, curled growth and sticky honeydew. Some aphids can spread plant viruses, so monitor young crops regularly.

## Practical prevention
Manage weeds around the crop, inspect new seedlings and avoid excessive nitrogen that produces very soft growth. Encourage natural enemies such as ladybird beetles and lacewings. On small infestations, remove affected parts or use a gentle water spray if appropriate for the crop.

Ask an extension officer to confirm the pest and next steps if it spreads. Follow current registered product labels and protect pollinators and beneficial insects.

Source: [DOA/Safe and Appropriate Use project](https://safe.doa.gov.lk/).
''',
        ),
        _article(
          id: 'caterpillar-damage-prevention',
          title: 'Preventing Caterpillar Damage in Vegetable Crops',
          summary:
              'Scout leaves and fruit for eggs, feeding holes and fresh frass, then remove crop refuges and identify the caterpillar.',
          category: ArticleCategory.pestControl,
          tags: ['SriLanka', 'Caterpillars', 'Vegetables', 'PestControl'],
          content: '''
## Scout before damage spreads
Check the tops and undersides of leaves, growing points and young fruit. Note fresh chewing, droppings and eggs. Different caterpillars attack different crops, so photograph or collect a sample safely for identification before choosing a control.

## Reduce pest pressure
Remove weeds and old crop residues that can shelter pests. Hand-pick eggs or larvae in small plots where safe and practical. Use crop covers or traps only when they suit the crop and do not interfere with pollination or beneficial insects.

For severe damage, contact DOA extension services. Use a registered product only when recommended for the identified pest and crop, and follow its label exactly.

Source: [DOA agriculture services](https://doa.gov.lk/).
''',
        ),
        _article(
          id: 'tomato-leaf-curl-management',
          title: 'Managing Tomato Leaf Curl Disease',
          summary:
              'Leaf curl can have viral or non-viral causes; inspect for whiteflies and get a diagnosis before deciding on control.',
          category: ArticleCategory.diseaseManagement,
          tags: ['SriLanka', 'Tomato', 'DiseaseManagement', 'Whitefly'],
          content: '''
## Recognize and confirm
Tomato yellow leaf curl virus may cause upward curling, yellow leaf margins, smaller leaves, stunting and flower drop. Whiteflies can transmit the virus. Similar symptoms may also result from other stresses, so do not diagnose from leaf shape alone.

## Reduce spread
Start with healthy seedlings, remove volunteer tomato plants and manage weeds that can host pests. Inspect plants for whiteflies and remove severely affected plants when advised. Clean tools and hands between affected and healthy areas.

There is no curative spray for a virus inside a plant. Ask a local DOA officer to confirm the cause and recommend locally appropriate vector management. Use only registered products according to their labels.

Source: [DOA HORDI Tomato Guide](https://doa.gov.lk/hordi-crop-tomato/).
''',
        ),
        _article(
          id: 'powdery-mildew-protected-crops',
          title: 'Preventing Powdery Mildew in Greenhouse Crops',
          summary:
              'Improve airflow, keep plants inspected and remove infected leaves to limit powdery mildew in protected crops.',
          category: ArticleCategory.diseaseManagement,
          tags: [
            'SriLanka',
            'Greenhouse',
            'PowderyMildew',
            'DiseaseManagement',
          ],
          content: '''
## Spot symptoms early
Powdery mildew often appears as pale patches followed by white, powdery growth on leaf surfaces. It can spread quickly in a dense crop. Confirm the diagnosis, since other leaf disorders can look similar.

## Reduce favorable conditions
Maintain suitable spacing, remove weeds and avoid allowing the canopy to become crowded. Ventilate a greenhouse when safe to do so and remove affected plant material without carrying it through healthy rows. Keep irrigation focused near roots rather than routinely wetting foliage.

If disease progresses, seek current DOA guidance for the crop and location. Use a registered fungicide only as directed on its label and observe harvest restrictions.

Source: [DOA HORDI Capsicum Guide](https://doa.gov.lk/hordi-crop-capsicum/).
''',
        ),
        _article(
          id: 'vegetable-fungal-disease-basics',
          title: 'Common Fungal Diseases in Vegetable Cultivation',
          summary:
              'Reduce leaf wetness, improve airflow and remove infected debris while confirming disease before treatment.',
          category: ArticleCategory.diseaseManagement,
          tags: [
            'SriLanka',
            'Vegetables',
            'FungalDisease',
            'DiseaseManagement',
          ],
          content: '''
## Check the pattern
Fungal diseases can cause leaf spots, mildew, blights, stem lesions and fruit rots. Photograph symptoms and note which plants are affected, recent rainfall and irrigation practices. Diagnosis matters because nutrient stress, bacteria and viruses can produce similar symptoms.

## General prevention
Use healthy planting material, allow air to move through the crop, avoid unnecessary overhead irrigation and clear diseased crop debris. Rotate crops where possible and keep tools clean. Do not compost heavily diseased material unless the composting process is known to destroy the pathogen.

Ask DOA extension staff to identify the disease. If a pesticide is recommended, follow the current registered label and harvest interval.

Source: [DOA HORDI crop resources](https://doa.gov.lk/hordi-crops/).
''',
        ),
        _article(
          id: 'root-rot-prevention-vegetables',
          title: 'Root Rot Prevention in Vegetable Beds',
          summary:
              'Prevent waterlogged roots with raised beds, clear drains and careful irrigation; isolate suspect plants for diagnosis.',
          category: ArticleCategory.diseaseManagement,
          tags: ['SriLanka', 'RootRot', 'Drainage', 'DiseaseManagement'],
          content: '''
## Keep roots aerated
Root and collar rots are more likely to become severe where water remains around roots. In Sri Lanka’s rainy periods, clear field drains and use raised beds where the site needs them. Avoid over-irrigation and do not move runoff from a diseased plot into a healthy one.

## Respond carefully
Wilting despite wet soil, darkened collars and declining plants need diagnosis. Remove badly affected plants and nearby contaminated material only after seeking advice on safe disposal. Clean tools and footwear before moving between plots.

Improve drainage and use crop rotation based on local recommendations. Fungicide or soil treatment choices depend on the confirmed cause; seek DOA advice and follow registered labels.

Source: [DOA HORDI Cucumber Guide](https://doa.gov.lk/hordi-crop-cucumber/).
''',
        ),
        _article(
          id: 'soil-fertility',
          title: 'Improving Soil Fertility Naturally in Sri Lanka',
          summary:
              'Build soil organic matter with mature compost, keep soil covered and use soil testing to guide nutrient decisions.',
          category: ArticleCategory.soilHealth,
          tags: ['SriLanka', 'SoilHealth', 'Compost', 'OrganicMatter'],
          featured: true,
          content: '''
## Build soil structure
Add clean, mature compost or other well-decomposed organic matter to improve soil structure and support soil life. Keep soil covered with suitable mulch or a planned cover crop where it will not harbor pests or compete with vegetables.

## Match inputs to the field
Avoid assuming that every bed needs the same fertilizer. Soil properties differ across Sri Lanka’s wet, intermediate and dry zones and even within a farm. Submit representative soil samples for analysis and follow the resulting crop-specific advice. Prevent erosion and avoid leaving beds bare during heavy rain.

Use manure only when well managed and suitable for food crops. Keep records of amendments and observe crop response over time.

Source: [DOA Soil and Plant Nutrition Division](https://doa.gov.lk/hordi-division5-soil-and-plant-nutrition/).
''',
        ),
        _article(
          id: 'compost-vegetable-farmers',
          title: 'Using Compost on Vegetable Farms',
          summary:
              'Use well-decomposed, clean compost and consider its quality and crop needs before applying it to beds.',
          category: ArticleCategory.soilHealth,
          tags: ['SriLanka', 'Compost', 'SoilHealth', 'Vegetables'],
          content: '''
## Choose and prepare compost
Use mature compost that is cool, crumbly and earthy-smelling rather than fresh manure or partly decomposed waste. Keep plastics, treated timber, diseased plant material and other contaminants out of the pile. Protect the pile from leaching during heavy rain while allowing appropriate aeration.

## Apply thoughtfully
Mix compost into beds before planting where appropriate, and keep it away from direct contact with edible produce. Compost quality and nutrient content vary, so it is not a fixed replacement for every fertilizer need. Soil and compost testing can help with decisions on larger or repeated applications.

For production-scale guidance, consult the DOA Soil and Plant Nutrition Division.

Source: [DOA Soil and Plant Nutrition Division](https://doa.gov.lk/hordi-division5-soil-and-plant-nutrition/).
''',
        ),
        _article(
          id: 'soil-ph-greenhouse-crops',
          title: 'Soil pH Management for Greenhouse Crops',
          summary:
              'Test soil or growing media before correcting pH; the suitable range depends on crop, soil and production system.',
          category: ArticleCategory.soilHealth,
          tags: ['SriLanka', 'SoilHealth', 'Greenhouse', 'SoilTesting'],
          content: '''
## Test before adjusting
Soil pH affects nutrient availability, but there is no single correction suitable for every crop or greenhouse bed. Collect a representative sample and use an accredited or recognized soil-testing service. Keep separate samples for areas with different crop history or visible growth problems.

## Make gradual, informed changes
Discuss the laboratory result with an agriculture officer before adding lime, sulfur or other amendments. Mix approved amendments evenly and allow time for them to react before planting. In substrate systems, test irrigation water and growing media where appropriate.

Record the test date, crop and any amendments so future results can be compared.

Source: [DOA soil and fertilizer testing services](https://doa.gov.lk/hordi-division5-soil-and-plant-nutrition/).
''',
        ),
        _article(
          id: 'raised-bed-drainage',
          title: 'Improving Drainage in Raised Vegetable Beds',
          summary:
              'Shape beds to shed excess rain and keep outlets clear, especially in wet-zone and monsoon conditions.',
          category: ArticleCategory.soilHealth,
          tags: ['SriLanka', 'SoilHealth', 'Drainage', 'RaisedBeds'],
          content: '''
## Plan for heavy rain
Raised beds can help protect vegetable roots from prolonged saturation. Set beds and paths according to the site’s slope and natural water flow, and provide a safe outlet for drains. Do not divert water onto neighboring plots or into unsafe areas.

## Maintain structure
Use stable bed edges and avoid working saturated soil, which can compact easily. Add mature organic matter where suitable and keep paths clear of debris. Inspect drains before and during periods of heavy rainfall.

If a site remains waterlogged, ask a local agriculture officer about crop choice, bed design and drainage options before investing in changes.

Source: [DOA HORDI Tomato Guide](https://doa.gov.lk/hordi-crop-tomato/).
''',
        ),
        _article(
          id: 'drip-irrigation-best-practices',
          title: 'Drip Irrigation Best Practices for Vegetable Farms',
          summary:
              'Check filters and emitters, water near the root zone and adjust irrigation for rain, soil and crop stage.',
          category: ArticleCategory.irrigation,
          tags: ['SriLanka', 'Irrigation', 'DripIrrigation', 'Greenhouse'],
          content: '''
## Keep the system working
Inspect filters, connectors and emitters routinely. Flush lines as recommended by the equipment supplier and repair leaks promptly. Uneven flow can leave parts of a bed too dry while other areas stay wet.

## Schedule by conditions
Check soil moisture near the active roots and account for recent rainfall, soil texture, crop size and greenhouse conditions. Avoid using a fixed schedule when weather or crop demand changes. Water slowly enough for the root zone to absorb it without runoff or ponding.

Keep water sources protected from contamination and consult local irrigation services for system design and water-quality questions.

Source: [DOA crop production resources](https://doa.gov.lk/agriculture-production/).
''',
        ),
        _article(
          id: 'tomato-capsicum-water-management',
          title: 'Water Management for Tomato and Capsicum',
          summary:
              'Maintain even root-zone moisture and adjust watering to rainfall, crop stage and soil drainage.',
          category: ArticleCategory.irrigation,
          tags: ['SriLanka', 'Tomato', 'Capsicum', 'Irrigation'],
          content: '''
## Avoid extremes
Tomato and capsicum need reliable moisture, but saturated roots are vulnerable to decline and disease. Water at the base of plants and check the soil rather than relying only on a calendar. During dry spells, increase monitoring; after rain, reduce irrigation and clear drains.

## Protect fruit quality
Large swings between dry soil and excess water can affect fruit quality, including cracking in tomato. Mulch may help buffer soil moisture when used appropriately. In protected structures, inspect beds because rainfall does not directly reach them.

Use local DOA recommendations for your variety, soil and production system.

Sources: [DOA Tomato](https://doa.gov.lk/hordi-crop-tomato/) and [Capsicum](https://doa.gov.lk/hordi-crop-capsicum/).
''',
        ),
        _article(
          id: 'avoid-overwatering-protected-crops',
          title: 'Avoiding Overwatering in Protected Cultivation',
          summary:
              'Monitor root-zone moisture, inspect drainage and adjust irrigation because covered crops receive less direct rainfall.',
          category: ArticleCategory.irrigation,
          tags: ['SriLanka', 'Greenhouse', 'Irrigation', 'RootHealth'],
          content: '''
## Read the crop and soil
Wilting can result from heat, root damage or disease as well as lack of water. Check soil moisture and roots before adding more water. Constantly wet media can reduce root oxygen and encourage root and collar rots.

## Improve control
Check emitters and irrigation timers, and account for rain entering through sides or vents. Water the root zone and allow excess water to drain away. Track irrigation adjustments alongside weather and crop symptoms to learn how a particular structure behaves.

For persistent wilting or disease symptoms, get a local diagnosis before changing irrigation or applying treatments.

Source: [DOA HORDI Cucumber Guide](https://doa.gov.lk/hordi-crop-cucumber/).
''',
        ),
        _article(
          id: 'safe-fertilizer-storage',
          title: 'Safe Fertilizer Storage on the Farm',
          summary:
              'Keep fertilizers labeled, dry and secured away from food, seed, children, animals and waterways.',
          category: ArticleCategory.storage,
          tags: ['SriLanka', 'Fertilizer', 'Storage', 'FarmSafety'],
          content: '''
Store fertilizer in its original, clearly labeled packaging in a dry, secure and ventilated place. Keep bags off damp floors and protect them from rain, direct heat and physical damage. Do not store fertilizer with food, animal feed, seed, pesticides or household items.

Keep the store locked and inaccessible to children and animals. Follow the product label and supplier safety information. Clean up spills using the instructions for that product; do not wash spills into drains, wells or waterways. Keep an inventory and use older stock first when it remains in good condition.

For a damaged or unidentified product, contact the supplier or local agriculture office for safe handling advice.
''',
        ),
        _article(
          id: 'fertilizer-planning-vegetables',
          title: 'Basic Fertilizer Planning for Vegetable Farmers',
          summary:
              'Base nutrient decisions on crop needs, soil tests and current DOA guidance rather than a one-size-fits-all schedule.',
          category: ArticleCategory.fertilizer,
          tags: ['SriLanka', 'Fertilizer', 'SoilTesting', 'Vegetables'],
          content: '''
## Plan from evidence
Crop nutrient needs vary with species, variety, soil, previous crops and production system. Test soil where possible and use current DOA recommendations for the crop and district. Keep a record of what was applied and when.

## Apply safely
Use a calibrated method, keep fertilizer away from stems and waterways, and avoid application immediately before heavy rain. Follow product instructions and protect workers during handling. Do not increase rates to compensate for unexplained poor growth; first check water, roots, pests and disease.

The DOA Soil and Plant Nutrition Division offers soil and nutrient analysis and advice.

Source: [DOA Soil and Plant Nutrition Division](https://doa.gov.lk/hordi-division5-soil-and-plant-nutrition/).
''',
        ),
        _article(
          id: 'npk-greenhouse-crops',
          title: 'Understanding NPK for Greenhouse Crops',
          summary:
              'NPK labels describe key nutrients, but crop-specific needs and soil or water tests should guide greenhouse use.',
          category: ArticleCategory.fertilizer,
          tags: ['SriLanka', 'NPK', 'Fertilizer', 'Greenhouse'],
          content: '''
NPK refers to nitrogen, phosphorus and potassium. These nutrients have different roles in plant growth, but a label ratio does not tell you the correct amount for every crop or growing medium. Over-application can waste money, harm plants and contribute to nutrient loss in water.

Use a soil or growing-media test and follow current DOA crop-specific advice. In fertigation systems, consider the quality of irrigation water and keep records of the products and changes made. Never mix fertilizers unless the product guidance confirms they are compatible.

Source: [DOA Soil and Plant Nutrition Division](https://doa.gov.lk/hordi-division5-soil-and-plant-nutrition/).
''',
        ),
        _article(
          id: 'calcium-potassium-management',
          title: 'Calcium and Potassium Management in Vegetables',
          summary:
              'Diagnose fruit and leaf disorders with soil, water and crop checks before changing calcium or potassium inputs.',
          category: ArticleCategory.fertilizer,
          tags: ['SriLanka', 'Fertilizer', 'Tomato', 'Capsicum'],
          content: '''
Calcium and potassium support important plant processes, but symptoms that resemble nutrient disorders may also be caused by irregular watering, damaged roots, salinity or disease. Do not diagnose a deficiency from a single symptom photo.

Maintain steady root-zone moisture and inspect drainage, roots and irrigation water. Use soil, plant or water testing where appropriate, then follow advice for the specific crop and production system. Avoid adding nutrients without evidence because excess salts can damage roots and disrupt uptake of other nutrients.

The DOA Soil and Plant Nutrition Division provides analysis and advice for soil, plants, water and fertilizers.

Source: [DOA Soil and Plant Nutrition Division](https://doa.gov.lk/hordi-division5-soil-and-plant-nutrition/).
''',
        ),
        _article(
          id: 'harvesting-tomatoes-stage',
          title: 'Harvesting Tomatoes at the Right Stage',
          summary:
              'Harvest according to market distance and ripeness, using clean hands and gentle handling to prevent bruising.',
          category: ArticleCategory.harvesting,
          tags: ['SriLanka', 'Tomato', 'Harvesting', 'PostHarvest'],
          content: '''
Tomato harvest stage depends on the variety, intended market and time to transport. Pick mature fruit carefully, avoiding squeezing or pulling that damages the plant. Use clean hands and clean containers; keep picked fruit out of direct sun.

Separate cracked, diseased or bruised fruit from sound produce. Sort consistently by maturity and quality, and move harvested fruit promptly to a shaded, clean area. Handle fruit gently during field packing and transport.

For crop-specific maturity guidance, consult the local buyer and DOA crop recommendations.

Source: [DOA HORDI Tomato Guide](https://doa.gov.lk/hordi-crop-tomato/).
''',
        ),
        _article(
          id: 'postharvest-vegetable-handling',
          title: 'Post-Harvest Handling of Vegetables',
          summary:
              'Shade, sort and handle produce gently, using clean containers and keeping harvested vegetables away from contaminants.',
          category: ArticleCategory.harvesting,
          tags: ['SriLanka', 'Harvesting', 'PostHarvest', 'Vegetables'],
          featured: true,
          content: '''
## Keep produce clean
Harvest with clean hands and tools. Use clean, smooth-sided crates rather than containers that crush or puncture vegetables. Keep produce off the soil and away from fuel, chemicals, animals and dirty water.

## Reduce heat and damage
Move produce to shade as soon as practical. Sort out bruised, diseased or contaminated items and avoid overfilling containers. Stack crates to allow air movement without putting excess weight on delicate produce. Keep different quality grades separate and plan transport to limit delays and rough handling.

Follow any buyer or food-safety requirements for washing, packing and temperature management.
''',
        ),
        _article(
          id: 'reduce-harvest-damage',
          title: 'Reducing Crop Damage During Harvest',
          summary:
              'Plan harvest routes, use clean tools and containers, and avoid harvesting wet or overheated produce where practical.',
          category: ArticleCategory.harvesting,
          tags: ['SriLanka', 'Harvesting', 'FarmHygiene', 'Vegetables'],
          content: '''
Prepare clean crates, shade and transport before picking begins. Harvest at a suitable time for the crop and weather, avoiding unnecessary handling of wet produce. Use tools designed for the crop and keep blades clean and sharp.

Do not throw, compress or overfill produce. Separate damaged or diseased items quickly so they do not injure or contaminate good produce. Train workers on the buyer’s quality requirements and keep a record of harvest date and field.

Review losses after each harvest and adjust picking, container size or transport arrangements where damage is occurring.
''',
        ),
        _article(
          id: 'seed-storage-farm-inputs',
          title: 'Safe Storage of Seeds and Farm Inputs',
          summary:
              'Keep seed dry, sealed and labeled, and separate it from fertilizers, pesticides, food and moisture.',
          category: ArticleCategory.storage,
          tags: ['SriLanka', 'Seeds', 'Storage', 'FarmSafety'],
          content: '''
Store seed in its original packet or a clean, sealed container with the crop, variety and date clearly recorded. Keep it cool and dry, away from direct sunlight, damp floors, pests and strong temperature changes. Use first-in, first-out stock rotation and check packets for damage before planting.

Store pesticides and fertilizers in separate, locked areas in their original labeled containers. Keep all inputs away from food, animal feed, children and waterways. Follow each product’s storage instructions and dispose of empty packages according to local guidance.
''',
        ),
        _article(
          id: 'basic-farm-input-storage',
          title: 'Basic Farm Input Storage Tips',
          summary:
              'Organize inputs by type, retain labels and safety data, and maintain a secure store protected from rain and heat.',
          category: ArticleCategory.storage,
          tags: ['SriLanka', 'Storage', 'FarmSafety', 'Fertilizer'],
          content: '''
Keep an organized, locked storage area with a dry floor, ventilation and protection from rain and direct sun. Retain original labels and safety instructions. Separate seeds, fertilizers, crop-protection products, tools, fuel and food; never transfer chemicals into drink or food containers.

Keep a simple inventory with purchase and opening dates. Inspect containers for leaks or damage and follow supplier instructions for cleanup. Keep emergency contact details and appropriate protective equipment accessible, but outside children’s reach.

Use local authority guidance for disposal of expired products and empty containers.
''',
        ),
        _article(
          id: 'preparing-vegetables-for-market',
          title: 'Preparing Vegetables for Market',
          summary:
              'Agree on buyer specifications, grade consistently and pack produce in clean crates that protect it during transport.',
          category: ArticleCategory.marketing,
          tags: ['SriLanka', 'Marketing', 'PostHarvest', 'Vegetables'],
          content: '''
Before harvest, confirm the buyer’s variety, size, maturity, packaging and delivery requirements. Harvest carefully and sort produce under shade. Remove soil and damaged items using methods appropriate for the crop and buyer; use only clean water if washing is required.

Pack similar grades together in clean, ventilated crates. Label the crop, grade, quantity and harvest date if the buyer requests it. Keep a record of input use and harvest lots to help answer quality questions.

Compare transport cost, expected price and likely time to sale before choosing a market route.
''',
        ),
        _article(
          id: 'reduce-postharvest-losses-sale',
          title: 'Reducing Post-Harvest Losses Before Sale',
          summary:
              'Coordinate harvest with buyers, reduce waiting time and protect produce from sun, impact and contamination.',
          category: ArticleCategory.marketing,
          tags: ['SriLanka', 'Marketing', 'PostHarvest', 'Harvesting'],
          content: '''
Many losses happen between picking and sale. Confirm demand and delivery arrangements before harvesting large quantities. Pick at a suitable maturity, move produce into shade quickly and use crates that prevent compression and bruising.

Keep harvested produce clean and separate from chemicals, animals and waste. Sort promptly and sell or process sound produce before quality declines. Track the quantity harvested, rejected, sold and lost to identify where changes could help.

Discuss packaging and quality standards with buyers and local farmer organizations.
''',
        ),
        _article(
          id: 'greenhouse-ventilation-basics',
          title: 'Greenhouse Ventilation Basics for Sri Lanka',
          summary:
              'Use adjustable openings and regular checks to limit excessive heat and humidity while protecting crops from heavy rain.',
          category: ArticleCategory.weather,
          tags: ['SriLanka', 'Greenhouse', 'Ventilation', 'Weather'],
          featured: true,
          content: '''
Protected structures can become hot and humid, especially in calm weather. Use doors, vents or roll-up sides to exchange air when conditions allow, while maintaining any screens needed to exclude pests. Check temperature and humidity at crop height rather than relying on outside conditions alone.

Openings and ventilation practices should match the structure, crop and weather. Secure doors and covers before strong winds and heavy rain. Keep vents and gutters clear and inspect frames for damage.

Ask local extension services or a qualified greenhouse supplier for design advice suited to the site and crop.
''',
        ),
        _article(
          id: 'protecting-crops-heavy-rain',
          title: 'Protecting Vegetable Crops During Heavy Rain',
          summary:
              'Clear drains, secure protected structures and inspect crops for waterlogging and disease after intense rainfall.',
          category: ArticleCategory.weather,
          tags: ['SriLanka', 'HeavyRain', 'Weather', 'Drainage'],
          content: '''
Before heavy rain, clear field drains and check that runoff has a safe outlet. Secure greenhouse covers, doors and equipment, and move seed and fertilizer stocks to dry storage. Do not enter flooded areas where electrical or structural hazards may exist.

After rainfall, check beds for standing water, erosion, damaged supports and exposed roots. Allow wet soil to drain before working it. Inspect crops for new leaf spots, rots or wilting and record affected areas.

Follow official weather and local disaster-management instructions, and seek DOA advice if crop damage or contamination is suspected.
''',
        ),
        _article(
          id: 'starting-small-greenhouse-sri-lanka',
          title: 'Starting a Small Greenhouse in Sri Lanka',
          summary:
              'Start with a marketable crop and a well-drained site, then budget for ventilation, water, maintenance and training.',
          category: ArticleCategory.general,
          tags: ['SriLanka', 'Greenhouse', 'Planning', 'Vegetables'],
          featured: true,
          content: '''
## Plan before building
Choose a crop based on local buyer demand, your experience and the site’s temperature, elevation and water supply. Visit nearby protected farms and speak with DOA extension staff before selecting a structure. Check drainage, access, wind exposure and reliable water quality.

## Budget for operation
Include seed or seedlings, growing media, irrigation, ventilation, pest exclusion, labor, repairs and transport—not only the structure. Start at a manageable scale and keep records of costs, harvest and rejects. Protected cultivation still needs monitoring for heat, disease and pests.

Compare quotations and seek local technical advice before construction or financing decisions.

Source: [DOA HORDI crop resources](https://doa.gov.lk/hordi-crops/).
''',
        ),
        _article(
          id: 'farm-hygiene-safety-basics',
          title: 'Farm Hygiene and Safety Basics',
          summary:
              'Keep tools and harvest containers clean, separate chemicals from food and use protective equipment as directed.',
          category: ArticleCategory.general,
          tags: ['SriLanka', 'FarmSafety', 'FarmHygiene', 'FoodSafety'],
          content: '''
Provide handwashing facilities and clean drinking water for workers. Keep harvest containers, tools and packing areas clean, and separate produce from chemicals, fuel, animals and waste. Remove crop debris and clean tools between fields, especially after working among diseased plants.

Store pesticides and fertilizers securely in their labeled containers. Use protective equipment required by the product label and wash after handling. Do not eat, drink or smoke while applying crop-protection products, and keep people and animals away from treated areas as instructed.

Follow current local occupational, food-safety and product-label requirements.
''',
        ),
      ];

  static KnowledgeArticle _article({
    required String id,
    required String title,
    required String summary,
    required ArticleCategory category,
    required List<String> tags,
    required String content,
    bool featured = false,
  }) =>
      KnowledgeArticle(
        id: id,
        titleEn: title,
        summaryEn: summary,
        contentEn: content.trim(),
        category: category,
        tags: tags,
        isFeatured: featured,
        createdAt: _publishedAt,
        updatedAt: _publishedAt,
      );
}

/// Keeps the source catalog available while preserving unrelated remote/user
/// articles. The removed teff seed is recognized by its historical ID.
class KnowledgeBaseCatalog {
  KnowledgeBaseCatalog._();

  static const legacySampleIds = <String>{'teff-guide'};

  static List<KnowledgeArticle> merge(Iterable<KnowledgeArticle> remote) {
    final builtIns = {
      for (final article in SriLankaKnowledgeArticles.all) article.id: article,
    };
    final userAndRemote = <String, KnowledgeArticle>{};

    for (final article in remote) {
      if (legacySampleIds.contains(article.id)) continue;
      final builtIn = builtIns[article.id];
      if (builtIn != null) {
        builtIns[article.id] = builtIn.copyWith(viewCount: article.viewCount);
      } else {
        userAndRemote[article.id] = article;
      }
    }

    return [...builtIns.values, ...userAndRemote.values];
  }

  static List<KnowledgeArticle> filter({
    required Iterable<KnowledgeArticle> articles,
    String query = '',
    ArticleCategory? category,
    String languageCode = 'en',
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    return articles.where((article) {
      if (category != null && article.category != category) return false;
      if (normalizedQuery.isEmpty) return true;
      final searchableText = [
        article.getTitle(languageCode),
        article.summaryEn,
        article.getContent(languageCode),
        article.tags.join(' '),
      ].join(' ').toLowerCase();
      return searchableText.contains(normalizedQuery);
    }).toList();
  }
}
