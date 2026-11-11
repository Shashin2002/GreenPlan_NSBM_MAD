# AI Crop Doctor update

The advisor welcome screen follows the supplied design: GreenPlan header,
greenhouse banner, robot illustration, reply-language chips, five feature
categories, question suggestions, example questions, and a fixed photo/voice/text
composer. It uses Home's existing bottom navigation and notification inbox.

## Connections

Home, the drawer, and AI Bot open the same advisor tab. Categories and the
Farm tools menu open the existing designer, greenhouse list, crop advisor and
library, disease scanner, mix calculator, yield prediction, weather, prices,
knowledge, field map, harvest calendar, harvest logging, farm profile, farm
records, income tracker, and cost analysis screens.

Each non-greeting question loads a fresh read-only snapshot for the signed-in
account: legacy crop schedules and fields, owned greenhouse plans (including
newer account-scoped device plans), farm profile, harvests, farm records, plots,
and the account's device finance ledger. Weather is fetched for saved farm
coordinates, without requesting a different device location. Missing/failed data
and truncated record lists are labelled. Phone numbers, buyer contacts, photos,
and other accounts' plans are omitted. Auth changes clear the conversation;
stale replies cannot be displayed for a different account.

Chat provides advice and reads records; saving/editing records remains in the
actual feature screens. Features already marked Coming soon remain unavailable.
The speech plugin fills editable text; microphone permission, browser/device
speech support, and the selected speech language are required. Voice never
submits a question automatically. Android and iOS permission declarations are
included; native device audio capture still needs a device check.

## Validation

- AI UI/account/advisor regression suite: 24 passing checks.
- Related AI transport, response rendering, disease scan, dashboard actions,
  navigation, and two visual captures: 24 passing checks; the existing optional
  live disease scan test remained skipped.
- Final UI/account/preview rerun: 16 passing checks.
- Configured live AI check: English, Sinhala, Tamil, Singlish and English-switch
  cases all passed. Results: build/greenhouse_ai_live_report.json.
- Preview captures: build/advisor-941.png and build/advisor-390.png.
- Android/iOS permission XML parsed successfully. Native audio permission and
  microphone hardware were not exercised by automated widget tests.

## Artwork

assets/advisor_robot.png was created with the built-in imagegen tool with a
transparent background. Prompt: Transparent background isolated friendly
GreenPlan greenhouse doctor robot mascot, polished soft 3D render. Cute compact
white robot with dark emerald rounded face screen, smiling glowing mint eyes,
two vivid green sprout leaves growing from head, small green ear panels, green
stethoscope around neck, right hand thumbs up, left hand beside body. A couple
of lush leaves behind at base. Front three-quarter view, full upper body and
hands, no cropping, no text, no logos, no UI, no background disk, clean alpha
transparency. Premium approachable farming assistant illustration for an app,
matches white and emerald green design.

The greenhouse banner reuses assets/dashboard_greenhouse.png.
