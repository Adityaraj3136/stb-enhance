import os, json, re

# All 30 Interfaces across 6 categories
interfaces = [
    # System & Monet Launcher (5)
    {
        'id': 'home-launcher',
        'category': 'system',
        'tabLabel': 'Monet Home',
        'img': './showcase_images/home_launcher.png',
        'tag': 'MODE: MONET_HOME_CLEAN',
        'badge': 'Monet Launcher',
        'title': 'Monet Launcher Home Screen',
        'shortDesc': 'Clean, bloat-free Android TV Home replacing carrier reliance/hotel launcher with 0.0s preroll ads.',
        'desc': 'Clean, bloat-free Android TV Home experience completely replacing the carrier Reliance/Hotel launcher. Boot preroll video loops and carrier telemetry hooks are permanently silenced, giving users instant cold-boot access to all installed applications.',
        'features': [
            {'strong': 'Zero Carrier Boot Prerolls', 'desc': 'Directly boots to Monet Home without unskippable reliance advertisements or forced videos.'},
            {'strong': 'Leanback Focus Navigation', 'desc': 'Optimized D-pad focus engine with instant response times and smooth row scrolling.'},
            {'strong': 'Monet Search Widget Guard', 'desc': 'Suppresses synthetic typing when on Home so voice queries are never dumped into the home search bar.'}
        ],
        'tags': ['com.klevico.monet', 'Zero Boot Ads', 'Leanback Grid', 'Instant Boot']
    },
    {
        'id': 'assistant-overlay',
        'category': 'system',
        'tabLabel': 'Voice Overlay',
        'img': './showcase_images/assistant_overlay.png',
        'tag': 'MODE: DEFAULT_HOME_ASSISTANT',
        'badge': 'Voice Overlay',
        'title': 'Monet Home Voice Assistant Overlay',
        'shortDesc': 'Universal translucent voice overlay executing app launches, media controls, and volume commands.',
        'desc': 'Pressing the physical remote Voice key on the Home screen or idle state triggers our custom VoiceRecognitionActivity. Completely replaces the carrier assistant, offering instant task execution, media controls, app launching, and smooth visual dialog feedback.',
        'features': [
            {'strong': 'Dynamic App Matching & Launching', 'desc': 'Scans installed packages, Leanback activities, and fuzzy aliases (e.g. "open spacedesk", "screen recorder").'},
            {'strong': 'Universal Hardware & Media Controls', 'desc': 'Directly executes "pause", "resume", "next song", "volume up", "mute", and "go home".'},
            {'strong': 'Graceful Missing App Guard', 'desc': 'Informs the user clearly when an app is not installed instead of hanging or erroring.'}
        ],
        'tags': ['is_assistant_mode=true', 'com.stb.smartremote', 'VoiceRecognitionActivity', 'Zero Accessibility']
    },
    {
        'id': 'system-home-grid',
        'category': 'system',
        'tabLabel': 'App Drawer',
        'img': './showcase_images/home.png',
        'tag': 'MODE: LEANBACK_APP_DRAWER',
        'badge': 'App Grid',
        'title': 'System App Grid & Sideload Drawer',
        'shortDesc': 'Direct access grid displaying all native TV and sideloaded Android applications without carrier restriction.',
        'desc': 'Full Leanback application grid giving immediate, unhindered access to all native TV and sideloaded Android applications. Bypasses carrier package hiding and hotel mode lockdowns.',
        'features': [
            {'strong': 'Complete Sideload Visibility', 'desc': 'Shows standard mobile APKs alongside Leanback TV apps without requiring separate sideload launchers.'},
            {'strong': 'Instant Cold-Boot Access', 'desc': 'Zero seconds waiting for carrier splash screens, login prompts, or cloud authentication tokens.'},
            {'strong': 'D-Pad Fast Scrolling', 'desc': 'Smooth vertical and horizontal pagination mapped directly to Bluetooth remote directional keys.'}
        ],
        'tags': ['Leanback Launcher', 'Sideload Drawer', 'Zero Restrictions', 'DirectBoot']
    },
    {
        'id': 'cast-switch-ui',
        'category': 'system',
        'tabLabel': 'Cast Switch',
        'img': './showcase_images/cast_toggle_screen.png',
        'tag': 'MODE: GOOGLE_CAST_DISCOVERY_SWITCH',
        'badge': 'Cast Switch',
        'title': 'Google Cast Discovery Switch Interface',
        'shortDesc': 'On-screen TV switch to toggle Cast receiver mDNS advertising on/off for privacy and session management.',
        'desc': 'Dedicated TV interface allowing users to toggle Google Cast Receiver (mediashell) mDNS advertising on and off. Enables privacy by hiding the STB from guest mobile devices and clearing active casting sessions cleanly.',
        'features': [
            {'strong': 'Real-Time mDNS Discovery Control', 'desc': 'Disables or enables Bonjour/Avahi network broadcasts without rebooting the STB.'},
            {'strong': 'Broadcast Receiver Sync', 'desc': 'Dispatches system intents to mediashell to flush active WebRTC mirroring pipelines.'},
            {'strong': 'Privacy & Session Guard', 'desc': 'Prevents neighbors or unauthorized network clients from hijacking TV display.'}
        ],
        'tags': ['com.stb.casttoggle', 'mDNS Control', 'Session Flush', 'Privacy Switch']
    },
    {
        'id': 'screen-recorder-ui',
        'category': 'system',
        'tabLabel': 'Screen Rec.',
        'img': './showcase_images/screen_recorder_ui.png',
        'tag': 'MODE: HARDWARE_SCREEN_RECORDER',
        'badge': 'Screen Recorder',
        'title': 'Hardware Screen Recorder Control Suite',
        'shortDesc': 'Dedicated TV recording interface supporting USB storage paths, custom resolutions, and physical hotkey control.',
        'desc': 'Integrated hardware screen recording suite built specifically for STB hardware. Supports high-framerate screen capture, internal and external USB storage paths, and immediate control via voice commands or physical remote hotkeys.',
        'features': [
            {'strong': 'Physical Hotkey Triggers', 'desc': 'Pressing Record (scancode 167) toggles recording; Play/Pause (164) pauses/resumes.'},
            {'strong': 'Storage Path Customization', 'desc': 'Switch seamlessly between internal storage and high-capacity USB flash drives.'},
            {'strong': 'Zero Frame Drop MediaCodec', 'desc': 'Encodes directly via hardware AVC/H.264 encoder with zero system slowdown.'}
        ],
        'tags': ['com.stb.screenrecorder', 'scancode=167', 'USB Storage', 'MediaCodec Hardware']
    },

    # SmartTube & 4K Streaming (7)
    {
        'id': 'st-listening',
        'category': 'smarttube',
        'tabLabel': 'Speech Orb',
        'img': './showcase_images/st_listening_live.png',
        'tag': 'MODE: SMARTTUBE_NATIVE_ORB',
        'badge': 'Speech Orb',
        'title': 'SmartTube Leanback Voice Search',
        'shortDesc': '100% keyboard-free voice search triggering the native speech orb with zero on-screen keyboard rendering.',
        'desc': '100% keyboard-free voice search. Pressing the physical remote Voice Assistant key in SmartTube smoothly suppresses the soft keyboard, jumps cursor to offset 0, moves focus to the native speech orb, and triggers speech capture instantly.',
        'features': [
            {'strong': '100% Keyboard-Free Experience', 'desc': 'Checks dumpsys input_method and instantly dismisses soft keyboard before it renders.'},
            {'strong': 'MOVE_HOME + DPAD Navigation', 'desc': 'Automated sequence moves cursor to home and selects SpeechOrbView with zero latency.'},
            {'strong': 'Transparent Proxy Bridge', 'desc': 'VoiceProxyService forwards audio directly to speech cloud and returns text seamlessly.'}
        ],
        'tags': ['org.smarttube.stable', 'SpeechOrbView', 'MOVE_HOME Navigation', 'No On-Screen Keyboard']
    },
    {
        'id': 'st-results',
        'category': 'smarttube',
        'tabLabel': 'Search Grid',
        'img': './showcase_images/st_search_results.png',
        'tag': 'MODE: SMARTTUBE_RESULTS_GRID',
        'badge': 'Search Grid',
        'title': 'SmartTube Dynamic Search Results',
        'shortDesc': 'Instant YouTube search results grid presented with Leanback cards and full remote D-pad navigation.',
        'desc': 'Voice search queries transcribe into SmartTube search tags and result cards. Users can navigate channels, playlists, and video results instantly without typing a single letter.',
        'features': [
            {'strong': 'Instant Query Submission', 'desc': 'Voice transcriptions directly populate search bar and trigger immediate backend query.'},
            {'strong': 'High-Definition Video Thumbnails', 'desc': 'Displays 4K video cards, duration badges, and channel avatars with smooth focus highlights.'},
            {'strong': 'Zero Google Play Services Dependency', 'desc': 'Works completely autonomously without microG or official Google Play framework.'}
        ],
        'tags': ['org.smarttube.stable', 'Leanback Cards', 'SearchTagsActivity', 'Autonomous Query']
    },
    {
        'id': 'st-player',
        'category': 'smarttube',
        'tabLabel': '4K Player',
        'img': './showcase_images/st_video_player.png',
        'tag': 'MODE: SMARTTUBE_4K_PLAYER',
        'badge': '4K Player',
        'title': 'SmartTube Ad-Free 4K Playback',
        'shortDesc': '4K HDR playback with built-in SponsorBlock, auto frame rate (AFR), and background audio playback.',
        'desc': 'Full-featured ad-free YouTube playback interface with SponsorBlock integration, automatic refresh rate switching (AFR), and background audio streaming managed cleanly via MediaNotificationListener.',
        'features': [
            {'strong': 'Complete Ad & Sponsor Blocking', 'desc': 'Zero commercial interruptions or banner ads during video and music playback.'},
            {'strong': 'Auto Frame Rate (AFR) Matching', 'desc': 'Syncs STB HDMI output refresh rate with source video (24fps, 50fps, 60fps) to eliminate judder.'},
            {'strong': 'MediaNotificationListener Bridge', 'desc': 'SmartRemote captures active playback sessions to pause/resume seamlessly across the OS.'}
        ],
        'tags': ['SponsorBlock', 'AFR Matching', 'MediaNotificationListener', '4K HDR Playback']
    },
    {
        'id': 'st-music-query',
        'category': 'smarttube',
        'tabLabel': 'Music Search',
        'img': './showcase_images/st_daga_bairi_results.png',
        'tag': 'MODE: SMARTTUBE_MUSIC_QUERY',
        'badge': 'Music Search',
        'title': 'Spoken Music & Artist Search Grid',
        'shortDesc': 'Accurate voice transcription and result cards for regional music, artists, and live concert streams.',
        'desc': 'Spoken voice search query transcribed cleanly for Hindi and regional music. The system routes the recognized audio string directly into SmartTube\'s search pipeline, surfacing official music videos and high-fidelity audio streams.',
        'features': [
            {'strong': 'Regional & Multilingual Audio Parsing', 'desc': 'Recognizes Hindi, regional dialects, and artist titles with high phonetic fidelity.'},
            {'strong': 'Instant Track Exploration', 'desc': 'Direct card navigation allows playing songs instantly with remote OK click.'},
            {'strong': 'Background Music Streaming', 'desc': 'Keeps audio playing while navigating home or switching between other TV tasks.'}
        ],
        'tags': ['Regional Audio', 'Music Search', 'Background Playback', 'SmartTube Next']
    },
    {
        'id': 'st-afr-sync',
        'category': 'smarttube',
        'tabLabel': 'AFR Sync',
        'img': './showcase_images/st_afr_status.png',
        'tag': 'MODE: SMARTTUBE_AFR_SYNC',
        'badge': 'AFR Sync',
        'title': 'Auto Frame Rate (AFR) Display Synchronization',
        'shortDesc': 'HDMI display mode auto-matching to source video framerate (24Hz / 50Hz / 60Hz) eliminating judder.',
        'desc': 'Native HDMI display synchronization status in SmartTube. Switches STB refresh rate dynamically to match the source video framerate, ensuring butter-smooth panning without pull-down stutter or micro-judder.',
        'features': [
            {'strong': '24Hz Cinematic Panning', 'desc': 'Eliminates 3:2 pulldown judder for film and cinematic content.'},
            {'strong': 'Dynamic Refresh Switching', 'desc': 'Automatically switches between 24Hz, 50Hz, and 60Hz depending on video stream.'},
            {'strong': 'Seamless HDMI Handshake', 'desc': 'Fast mode switching without losing audio sync or triggering TV signal disconnect.'}
        ],
        'tags': ['AFR Mode', 'Display Sync', '24Hz Cinematic', 'Zero Judder']
    },
    {
        'id': 'st-player-menu',
        'category': 'smarttube',
        'tabLabel': 'Player Menu',
        'img': './showcase_images/st_player_menu.png',
        'tag': 'MODE: SMARTTUBE_IN_PLAYER_CONTROLS',
        'badge': 'Player Controls',
        'title': 'SmartTube In-Player Quality & Track Menu',
        'shortDesc': 'Full in-player overlay showing resolution selector, audio track selection, and SponsorBlock filters.',
        'desc': 'In-player OSD menu showing granular video stream selection (AV1, VP9, H.264), subtitle streams, playback speed, and SponsorBlock segment skipping configuration.',
        'features': [
            {'strong': 'Granular Video Codec Control', 'desc': 'Select between AV1, VP9, and H.264 hardware decoding profiles.'},
            {'strong': 'SponsorBlock Segment Filters', 'desc': 'Toggle auto-skip for intros, sponsor segments, self-promo, and outro credits.'},
            {'strong': 'Playback Speed Adjuster', 'desc': 'Fine-grained speed increments from 0.25x up to 3.0x with pitch correction.'}
        ],
        'tags': ['In-Player Menu', 'AV1 / VP9', 'SponsorBlock OSD', 'Codec Selection']
    },
    {
        'id': 'st-sidebar',
        'category': 'smarttube',
        'tabLabel': 'Nav Drawer',
        'img': './showcase_images/st_sidebar.png',
        'tag': 'MODE: SMARTTUBE_NAV_DRAWER',
        'badge': 'Navigation Drawer',
        'title': 'SmartTube Sidebar Navigation & Channels',
        'shortDesc': 'Quick-access navigation rail for Subscriptions, History, Playlists, and Trending feeds.',
        'desc': 'Collapsible Leanback navigation sidebar providing instant switching across Subscriptions, Watch Later, History, Liked Videos, and Channel Playlists with zero remote latency.',
        'features': [
            {'strong': 'Instant Section Switching', 'desc': 'Fast D-pad navigation across content libraries without full-page reloading.'},
            {'strong': 'Account & Sync Integration', 'desc': 'Supports multiple YouTube profiles and local channel bookmarks.'},
            {'strong': 'Remote D-Pad Navigation', 'desc': 'Clean back-stack navigation handling returning focus smoothly to the active video.'}
        ],
        'tags': ['Navigation Rail', 'Subscriptions', 'Leanback Sidebar', 'Zero Latency']
    },

    # Live TV (Fenyx JTV) Integration (5)
    {
        'id': 'jtv-guide',
        'category': 'livetv',
        'tabLabel': 'Channel Guide',
        'img': './showcase_images/jtv_guide.png',
        'tag': 'MODE: LIVE_TV_GUIDE_NAV',
        'badge': 'Channel Guide',
        'title': 'Live TV 551-Channel Guide & EPG',
        'shortDesc': 'Full EPG electronic program guide with dynamic search and instant channel switching across 551 channels.',
        'desc': 'Integrated live channel browsing with fast EPG data, categories (News, Sports, Entertainment, Regional), and dynamic channel filtering updated as the user speaks channel names.',
        'features': [
            {'strong': 'Instant Channel Surfing', 'desc': 'Fast channel switching with zero buffering lag or carrier authentication errors.'},
            {'strong': 'Dynamic EPG Filter', 'desc': 'Live filter channel list by spoken names (e.g. "Star Sports", "Aaj Tak", "Colors").'},
            {'strong': 'Physical TV Hotkey Binding', 'desc': 'Physical remote LIVE TV button (scanCode 377 / KEYCODE_TV) directly boots JTV.'}
        ],
        'tags': ['com.fenyx.jtv', 'EPG Guide', 'scanCode=377', 'Live TV Streaming']
    },
    {
        'id': 'jtv-speak',
        'category': 'livetv',
        'tabLabel': 'Speak Bridge',
        'img': './showcase_images/jtv_screen_speak.png',
        'tag': 'MODE: IN_APP_SPEAK_INTENT_GUARD',
        'badge': 'Live TV Voice',
        'title': 'Live TV (Fenyx JTV) In-App Voice Search',
        'shortDesc': 'Third-party Live TV speech recognition bridge eliminating infinite button re-trigger loops.',
        'desc': 'Third-party Live TV player utilizing Android SpeechRecognizer contract. When the user navigates to the on-screen "Speak" button and presses OK, our proxy handles speech capture cleanly and returns results directly without re-triggering the button.',
        'features': [
            {'strong': 'startActivityForResult Contract Guard', 'desc': 'Delivers query via setResult(RESULT_OK) and strictly finishes without synthetic typing thread.'},
            {'strong': 'Zero-Enter Dynamic Filter Protection', 'desc': 'Omit trailing KEYCODE_ENTER because JTV dynamically filters channel results as text updates.'},
            {'strong': 'Eliminates Infinite Loop Bug', 'desc': 'Prevents the on-screen Speak button from being clicked repeatedly by trailing synthetic keystrokes.'}
        ],
        'tags': ['com.fenyx.jtv', 'startActivityForResult', 'Zero-Enter Filter', 'Intent Contract Guard']
    },
    {
        'id': 'jtv-search-ready',
        'category': 'livetv',
        'tabLabel': 'Category Selector',
        'img': './showcase_images/jtv_search_ready.png',
        'tag': 'MODE: LIVE_TV_SEARCH_CATEGORIES',
        'badge': 'Search Filter',
        'title': 'Live TV Search & Category Selector',
        'shortDesc': 'Category and language filtering view ready for spoken queries with instant on-screen focus.',
        'desc': 'Search ready state in Fenyx JTV displaying category badges (All, HD, Sports, Entertainment, News) and input field. Voice queries automatically populate and narrow down matching channel streams.',
        'features': [
            {'strong': 'Instant Focus Landing', 'desc': 'Positions remote cursor directly in the search field without requiring manual navigation.'},
            {'strong': 'Category & Language Segregation', 'desc': 'Easily browse HD channels, regional feeds, and national broadcasts.'},
            {'strong': 'Dynamic Query Highlighting', 'desc': 'Spoken channel names are matched in real time against channel titles and EPG descriptions.'}
        ],
        'tags': ['Category Filter', 'HD Channels', 'Focus Management', 'Channel Search']
    },
    {
        'id': 'jtv-after-query',
        'category': 'livetv',
        'tabLabel': 'Filtered List',
        'img': './showcase_images/jtv_after_84.png',
        'tag': 'MODE: LIVE_TV_QUERY_RESULTS',
        'badge': 'Dynamic Filter',
        'title': 'Live TV Spoken Query Channel Filter',
        'shortDesc': 'Dynamic channel results filtered in real time as the user speaks without triggering enter re-click loops.',
        'desc': 'Real-time channel filtering displaying matching channels immediately upon voice capture. The engine omits trailing Enter keystrokes to prevent re-opening the speech dialog, allowing immediate D-pad channel selection.',
        'features': [
            {'strong': 'Dynamic Query Matching', 'desc': 'Channels update with each recognized phoneme without pressing Enter.'},
            {'strong': 'Loop Prevention Architecture', 'desc': 'Voice recognition finishes cleanly and returns focus directly to the first channel card.'},
            {'strong': 'One-Click Channel Tune', 'desc': 'Hitting OK on any result instantly tunes into the live MPEG-TS/HLS stream.'}
        ],
        'tags': ['Dynamic Results', 'Zero Enter', 'Instant Tuning', 'Live Channels']
    },
    {
        'id': 'jtv-fullscreen-stream',
        'category': 'livetv',
        'tabLabel': 'Live Player',
        'img': './showcase_images/jtv_screen_current.png',
        'tag': 'MODE: LIVE_TV_FULLSCREEN_STREAM',
        'badge': 'Live Streaming',
        'title': 'Live TV Fullscreen Stream & Player Info',
        'shortDesc': 'High-definition live broadcast playback with channel metadata, resolution info, and low-latency buffer.',
        'desc': 'Fullscreen live TV stream playing high-definition broadcast channels with hardware MPEG-TS/HLS decoding. Pressing remote OK or Info reveals channel metadata, current program time, and stream bitrate.',
        'features': [
            {'strong': 'Low-Latency Buffer Engine', 'desc': 'Instant video playback with sub-second channel tuning times.'},
            {'strong': 'Hardware H.264/HEVC Decoding', 'desc': 'Uses STB hardware video decoder for smooth 1080p 50fps broadcast playback.'},
            {'strong': 'Remote Channel Up/Down Mapping', 'desc': 'Physical CH+ and CH- remote keys cycle smoothly through favorite channels.'}
        ],
        'tags': ['Fullscreen Playback', 'HLS / MPEG-TS', 'Hardware Decode', 'Sub-Second Tuning']
    },

    # Disney+ Hotstar OTT Integration (5)
    {
        'id': 'hotstar-browse',
        'category': 'hotstar',
        'tabLabel': 'Hotstar Browse',
        'img': './showcase_images/hotstar_browse.png',
        'tag': 'MODE: HOTSTAR_CATALOG_BROWSE',
        'badge': 'OTT Catalog',
        'title': 'Disney+ Hotstar Catalog Interface',
        'shortDesc': 'Rich Leanback OTT catalog with quick voice shortcuts and hardware hotkey mapping.',
        'desc': 'Full-featured Disney+ Hotstar Android TV interface. Hotkey router maps remote Hotstar button directly to this app, while holding the OK button (scanCode 353) activates in-app speech.',
        'features': [
            {'strong': 'Dedicated Hotkey Launcher', 'desc': 'Physical Hotstar remote key (F8/F9 / scanCode 184/186) launches app directly.'},
            {'strong': 'OK Long-Press Speech Trigger', 'desc': 'Holding the physical remote OK button for 350ms triggers voice search effortlessly.'},
            {'strong': 'Seamless Back Bypass', 'desc': 'Custom BACK interceptor prevents annoying exit confirmation dialogs.'}
        ],
        'tags': ['in.startv.hotstar', 'scanCode=184/186', 'OK Long-Press', 'OTT Catalog']
    },
    {
        'id': 'hotstar-listen',
        'category': 'hotstar',
        'tabLabel': 'Mic Bridge',
        'img': './showcase_images/hotstar_listening.png',
        'tag': 'MODE: HOTSTAR_HOLD_TO_TALK',
        'badge': 'Hotstar Voice',
        'title': 'Disney+ Hotstar Voice & Mic Bridge',
        'shortDesc': 'Hold-to-Talk simulation and real-time audio waveform feedback for Disney+ Hotstar.',
        'desc': 'Disney+ Hotstar uses a custom "Hold to Talk" voice recognition interface. SmartRemote integrates with Hotstar by simulating continuous touch/hold events on the speech orb or initiating direct speech intents.',
        'features': [
            {'strong': 'Hold-to-Talk Simulation', 'desc': 'Dispatches synthetic down/up events to satisfy Hotstar\'s press-and-hold requirement.'},
            {'strong': 'Live Waveform Transcription', 'desc': 'Real-time audio level feedback rendered cleanly in Hotstar\'s custom audio dialog.'},
            {'strong': 'Instant Browse Navigation', 'desc': 'Users can trigger speech directly from any browse screen without opening search manually.'}
        ],
        'tags': ['in.startv.hotstar', 'Hold-to-Talk', 'Live Waveform', 'SpeechRecognizer Bridge']
    },
    {
        'id': 'hotstar-results',
        'category': 'hotstar',
        'tabLabel': 'Voice Results',
        'img': './showcase_images/hotstar_after_voice.png',
        'tag': 'MODE: HOTSTAR_SEARCH_RESULTS',
        'badge': 'Search Results',
        'title': 'Disney+ Hotstar Voice Search Results',
        'shortDesc': 'Rich movie and show cards populated instantly from spoken speech input.',
        'desc': 'Post-voice search view in Disney+ Hotstar showing matching films, series, and live sporting events. The virtual keyboard is suppressed, landing remote focus directly on the top matching title.',
        'features': [
            {'strong': 'Auto Focus on First Match', 'desc': 'Remote focus lands squarely on the top movie poster for immediate playback.'},
            {'strong': 'Keyboard Dismissal Guard', 'desc': 'Soft keyboard is dismissed immediately upon transcription completion.'},
            {'strong': 'Voice Query Breadcrumb', 'desc': 'Shows spoken search string clearly in the header search bar.'}
        ],
        'tags': ['Search Results', 'Poster Grid', 'Keyboard Suppress', 'Top Focus']
    },
    {
        'id': 'hotstar-poster',
        'category': 'hotstar',
        'tabLabel': 'Poster Focus',
        'img': './showcase_images/hotstar_on_poster.png',
        'tag': 'MODE: HOTSTAR_POSTER_FOCUS',
        'badge': 'Poster Focus',
        'title': 'Disney+ Hotstar Title Focus & Synopsis View',
        'shortDesc': 'Movie selection state with synopsis, genre tags, and instant Play/Watchlist action triggers.',
        'desc': 'Active poster focus view in Disney+ Hotstar displaying content rating, audio languages, subtitle availability, and direct Play action. Navigating via remote D-pad is smooth and fluid.',
        'features': [
            {'strong': 'Content Metadata Display', 'desc': 'Instant preview of movie length, release year, genres, and audio streams.'},
            {'strong': 'One-Click Playback', 'desc': 'Pressing OK on the focused poster triggers immediate DRM playback.'},
            {'strong': 'Direct D-Pad Navigation', 'desc': 'High-contrast focus border ensures effortless remote navigation in the dark.'}
        ],
        'tags': ['Poster Focus', 'Metadata Preview', 'One-Click Play', 'Leanback UI']
    },
    {
        'id': 'hotstar-combo',
        'category': 'hotstar',
        'tabLabel': 'Multi-Row Nav',
        'img': './showcase_images/hotstar_combo_test.png',
        'tag': 'MODE: HOTSTAR_COMBO_NAVIGATION',
        'badge': 'Navigation Flow',
        'title': 'Disney+ Hotstar Multi-Row Navigation Flow',
        'shortDesc': 'Complex carousel and multi-row navigation handling without input drops or focus traps.',
        'desc': 'Demonstration of complex multi-row browsing in Hotstar\'s catalog. The custom input router prevents focus lockups between hero banners, continue-watching carousels, and bottom navigation rails.',
        'features': [
            {'strong': 'Zero Focus Traps', 'desc': 'Ensures remote D-pad can smoothly escape sticky hero banners and carousels.'},
            {'strong': 'Smooth Back Handling', 'desc': 'Pressing BACK returns to previous row instead of exiting to Home abruptly.'},
            {'strong': 'Low-Latency Remote Input', 'desc': 'Unbuffered key dispatch guarantees immediate remote response.'}
        ],
        'tags': ['Carousel Navigation', 'Zero Focus Traps', 'Back Handling', 'Smooth Browsing']
    },

    # Castle TV Cinema & Streaming (5)
    {
        'id': 'castle-va',
        'category': 'castle',
        'tabLabel': 'Castle Voice',
        'img': './showcase_images/castle_va_active.png',
        'tag': 'MODE: CASTLE_TV_AUTO_SEARCH',
        'badge': 'Castle Voice',
        'title': 'Castle TV Search & Suggestion Engine',
        'shortDesc': 'Context-aware search automation typing spoken queries and focusing movie banners.',
        'desc': 'Context-aware search automation. When voice search is triggered inside Castle TV, the engine opens the search screen, types the transcribed query, submits search, closes the keyboard, and lands focus squarely on the first content banner.',
        'features': [
            {'strong': 'Contextual Search Screen Detection', 'desc': 'Automatically identifies SearchActivity and activates specialized typing pipeline.'},
            {'strong': 'Input Clearing & Auto-Submit', 'desc': 'Deletes any pre-existing text before inserting spoken query and pressing Enter.'},
            {'strong': 'Seamless Back Bypass', 'desc': 'Custom BACK key interceptor exits search cleanly to the main movie categories.'}
        ],
        'tags': ['com.gxnet.castle.indiatv', 'SearchActivity', 'Banner 1 Focus', 'Auto-Type Pipeline']
    },
    {
        'id': 'castle-movie',
        'category': 'castle',
        'tabLabel': 'Movie Details',
        'img': './showcase_images/castle_movie_page.png',
        'tag': 'MODE: CASTLE_TV_MOVIE_DETAILS',
        'badge': 'Movie Details',
        'title': 'Castle TV Movie & Stream Details',
        'shortDesc': 'Direct navigation to movie streams with automated keyboard dismiss and focus landing.',
        'desc': 'Movie details screen rendered after an automated voice search query. Displays synopsis, source servers, resolution options, and instant playback trigger with one tap of the remote OK button.',
        'features': [
            {'strong': 'One-Click Playback', 'desc': 'Immediate focus landing on Play/Stream button after voice search completion.'},
            {'strong': 'Multi-Server Selection', 'desc': 'Easily switch streaming sources without on-screen keyboard obstruction.'},
            {'strong': 'Netflix Remote Key Mapping', 'desc': 'Physical Netflix button (F7 / scanCode 185) directly opens Castle TV.'}
        ],
        'tags': ['com.gxnet.castle.indiatv', 'scanCode=185', 'One-Click Playback', 'Stream Details']
    },
    {
        'id': 'castle-vikram',
        'category': 'castle',
        'tabLabel': 'Vikram Movie',
        'img': './showcase_images/castle_vikram.png',
        'tag': 'MODE: CASTLE_TV_TITLE_VIKRAM',
        'badge': 'Vikram Detail',
        'title': 'Castle TV "Vikram" Movie & Multi-Server Hub',
        'shortDesc': 'Movie detail view for action film "Vikram" showing synopsis, streaming servers, and resolution list.',
        'desc': 'Detailed view for the movie "Vikram" located via voice assistant. Displays high-resolution movie backdrop, synopsis, audio dubbing tracks, and multi-server streaming links with remote focus ready to play.',
        'features': [
            {'strong': 'Multi-Server Stream Selection', 'desc': 'Fast switching between high-speed streaming CDN nodes.'},
            {'strong': 'Audio Language & Dub Selector', 'desc': 'Direct access to Hindi, Tamil, Telugu, and English audio options.'},
            {'strong': 'One-Touch Stream Launch', 'desc': 'Direct playback initialization without ads or web redirects.'}
        ],
        'tags': ['Vikram Movie', 'Multi-Server', 'Audio Tracks', 'Fast CDN']
    },
    {
        'id': 'castle-dabangg',
        'category': 'castle',
        'tabLabel': 'Dabangg Movie',
        'img': './showcase_images/castle_dabangg.png',
        'tag': 'MODE: CASTLE_TV_TITLE_DABANGG',
        'badge': 'Dabangg Detail',
        'title': 'Castle TV "Dabangg" Movie & Playback Options',
        'shortDesc': 'Action blockbuster movie page with episode/part selection and instant resume capability.',
        'desc': 'Movie streaming screen for "Dabangg" surfaced through voice automation. Focus is placed directly on the primary video player button, allowing instant streaming with one click of the physical remote OK button.',
        'features': [
            {'strong': 'Instant Playback Resume', 'desc': 'Picks up right where the user left off with zero buffering.'},
            {'strong': 'Stream Resolution Toggle', 'desc': 'Easily switch between 720p, 1080p, and 4K streams based on network speed.'},
            {'strong': 'Cast Hotkey Integration', 'desc': 'Direct hotkey mapping allows jumping into movie catalogs anytime.'}
        ],
        'tags': ['Dabangg Movie', 'Resume Playback', 'Resolution Toggle', 'Cinema Streaming']
    },
    {
        'id': 'castle-input-test',
        'category': 'castle',
        'tabLabel': 'Input Test',
        'img': './showcase_images/castle_input_test.png',
        'tag': 'MODE: CASTLE_TV_AUTOMATED_INPUT',
        'badge': 'Auto-Input Test',
        'title': 'Castle TV Automated Search Detection & Input',
        'shortDesc': 'Search activity detection, synthetic text injection, and keyboard suppression test.',
        'desc': 'Internal test screen verifying the automated text injection pipeline in Castle TV. Confirms that synthetic typing correctly targets the search edit text without leaking focus to background buttons or opening the soft keyboard.',
        'features': [
            {'strong': 'Focused Input Detection', 'desc': 'Verifies active window focus on SearchEditText before dispatching key events.'},
            {'strong': 'UTF-8 Text Injection', 'desc': 'Injects complex multi-word movie queries with zero character drops.'},
            {'strong': 'Automated Keyboard Dismiss', 'desc': 'Dispatches hideSoftInputFromWindow to keep the screen uncluttered.'}
        ],
        'tags': ['SearchEditText', 'Synthetic Injection', 'Keyboard Dismiss', 'Focus Verification']
    },

    # System Diagnostics & Hardware Tools (3)
    {
        'id': 'cast-debug',
        'category': 'tools',
        'tabLabel': 'Cast Diag',
        'img': './showcase_images/cast_debug.png',
        'tag': 'MODE: CAST_DEBUG_EUREKA_INFO',
        'badge': 'Cast Diagnostics',
        'title': 'Google Cast Port 8008 Diagnostics & Eureka Info',
        'shortDesc': 'Cast Receiver HTTP 8008 Eureka Info diagnostics verifying mDNS, build version, and WebRTC stack.',
        'desc': 'Network diagnostics interface verifying the official Google Cast Receiver (mediashell) HTTP endpoints on ports 8008 and 8009. Validates JSON Eureka Info, SSDP discovery announcements, and WebRTC streaming connectivity.',
        'features': [
            {'strong': 'HTTP Port 8008 Eureka Info', 'desc': 'Returns official device JSON containing build_version, model_name, and bssid.'},
            {'strong': 'Port 8009 TLS Handshake', 'desc': 'Verifies TLS 1.3 socket availability for encrypted Google Cast V2 channels.'},
            {'strong': 'Zero Reconnect Hang', 'desc': 'Validates that mediashell cleans up WebRTC socket handles upon cast disconnect.'}
        ],
        'tags': ['Port 8008 Eureka Info', 'Port 8009 TLS', 'SSDP Discovery', 'WebRTC Mirroring']
    },
    {
        'id': 'st-dev-options',
        'category': 'tools',
        'tabLabel': 'Codec Config',
        'img': './showcase_images/st_dev_options.png',
        'tag': 'MODE: HARDWARE_CODEC_DEV_OPTIONS',
        'badge': 'Codec Config',
        'title': 'Hardware Video Codecs & Low-Latency Buffer Settings',
        'shortDesc': 'Advanced developer settings configuring hardware H.264/HEVC/AV1 decoders and buffer profiles.',
        'desc': 'Granular hardware configuration interface for STB video decoding. Allows fine-tuning low-latency buffering, hardware decoder surface rendering, and audio track passthrough for optical/HDMI ARC systems.',
        'features': [
            {'strong': 'Hardware Surface Rendering', 'desc': 'Direct rendering to SurfaceView bypassing compositor overhead.'},
            {'strong': 'Low-Latency Buffer Profiles', 'desc': 'Tunes network packet buffers for instant live stream start.'},
            {'strong': 'Multi-Channel Audio Passthrough', 'desc': 'Enables Dolby Digital (AC3) and DTS 5.1 passthrough to AVRs.'}
        ],
        'tags': ['Hardware Codecs', 'SurfaceView', 'Low-Latency Buffer', 'Dolby Passthrough']
    },
    {
        'id': 'st-set',
        'category': 'tools',
        'tabLabel': 'Player Config',
        'img': './showcase_images/st_set.png',
        'tag': 'MODE: ADVANCED_PLAYER_SETTINGS',
        'badge': 'Player Config',
        'title': 'Advanced Player Engine & Network Configurations',
        'shortDesc': 'Streaming buffer thresholds, IPv4/IPv6 socket preference, and SponsorBlock category filters.',
        'desc': 'In-depth settings view for playback tuning. Configures maximum video buffer depth, TCP socket buffer sizing, IPv4 preference over congested IPv6 tunnels, and granular SponsorBlock skip categories.',
        'features': [
            {'strong': 'Custom TCP Socket Buffers', 'desc': 'Maximizes video throughput on high-speed fiber broadband connections.'},
            {'strong': 'Granular Skip Rules', 'desc': 'Configure whether to auto-skip, show a skip button, or ignore specific video segments.'},
            {'strong': 'Persistent UI Theme', 'desc': 'Dark OLED interface designed for high contrast and minimal eye strain in dark home theaters.'}
        ],
        'tags': ['TCP Buffer Sizing', 'IPv4 Preference', 'SponsorBlock Skip Rules', 'OLED Dark Mode']
    }
]

def update_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    # 1. Update Header Pills
    content = content.replace(
        '<span class="pill" style="border-color: rgba(56, 189, 248, 0.4); color: #38bdf8;">📸 13 Live STB Captures</span>',
        '<span class="pill" style="border-color: rgba(56, 189, 248, 0.4); color: #38bdf8;">📸 30 Live STB Captures</span>'
    )

    # 2. Update CTA button in hero
    content = content.replace(
        '<a href="#gallery" class="cta-btn cta-secondary"><span>🖼️ Visual Screenshot Gallery (13)</span></a>',
        '<a href="#gallery" class="cta-btn cta-secondary"><span>🖼️ Visual Screenshot Gallery (30)</span></a>'
    )

    # 3. Update Metrics Grid
    content = content.replace(
        '<div class="metric-value">13 Screens</div>',
        '<div class="metric-value">30 Screens</div>'
    )
    content = content.replace(
        '<div class="metric-sub">Home, SmartTube, JTV, Hotstar, Cast, etc.</div>',
        '<div class="metric-sub">Home, SmartTube, JTV, Hotstar, Castle, Cast & Diag.</div>'
    )

    # 4. Update Showcase Category Filter Bar
    old_showcase_filter = '''    <!-- Category Filter Bar -->
    <div class="filter-pills-row">
      <button class="filter-pill-btn active" onclick="filterShowcaseCategory('all')">All Interfaces (13)</button>
      <button class="filter-pill-btn" onclick="filterShowcaseCategory('system')">Voice & System (3)</button>
      <button class="filter-pill-btn" onclick="filterShowcaseCategory('streaming')">SmartTube & Video (3)</button>
      <button class="filter-pill-btn" onclick="filterShowcaseCategory('ott')">Live TV & OTT (4)</button>
      <button class="filter-pill-btn" onclick="filterShowcaseCategory('tools')">Cast & Tools (3)</button>
    </div>'''

    new_showcase_filter = '''    <!-- Category Filter Bar -->
    <div class="filter-pills-row">
      <button class="filter-pill-btn active" onclick="filterShowcaseCategory('all', event)">All Interfaces (30)</button>
      <button class="filter-pill-btn" onclick="filterShowcaseCategory('system', event)">System & Monet (5)</button>
      <button class="filter-pill-btn" onclick="filterShowcaseCategory('smarttube', event)">SmartTube 4K (7)</button>
      <button class="filter-pill-btn" onclick="filterShowcaseCategory('livetv', event)">Live TV Guide (5)</button>
      <button class="filter-pill-btn" onclick="filterShowcaseCategory('hotstar', event)">Disney+ Hotstar (5)</button>
      <button class="filter-pill-btn" onclick="filterShowcaseCategory('castle', event)">Castle TV Movies (5)</button>
      <button class="filter-pill-btn" onclick="filterShowcaseCategory('tools', event)">Cast & Diagnostics (3)</button>
    </div>'''

    content = content.replace(old_showcase_filter, new_showcase_filter)

    # 5. Update Visual Gallery Header & Add Gallery Filter Pills
    old_gallery_section = '''    <!-- Visual Gallery Grid (All 13 Screenshots) -->
    <div id="gallery" class="section-header">
      <div>
        <h2 class="section-title">🖼️ Comprehensive Screenshot Gallery (All 13 Features)</h2>
        <p class="section-desc">Click or tap any screenshot to inspect in high-resolution with detailed operational analysis.</p>
      </div>
    </div>

    <div class="gallery-grid" id="gallery-grid">
      <!-- Dynamically injected gallery cards -->
    </div>'''

    new_gallery_section = '''    <!-- Visual Gallery Grid (All 30 Screenshots) -->
    <div id="gallery" class="section-header">
      <div>
        <h2 class="section-title">🖼️ Comprehensive Screenshot Gallery (All 30 Features)</h2>
        <p class="section-desc">Click or tap any screenshot to inspect in high-resolution with detailed operational analysis.</p>
      </div>
    </div>

    <!-- Gallery Category Filter Bar -->
    <div class="filter-pills-row" style="margin-top: 14px; margin-bottom: 22px;">
      <button class="filter-pill-btn gallery-filter active" onclick="filterGalleryCategory('all', event)">All Screenshots (30)</button>
      <button class="filter-pill-btn gallery-filter" onclick="filterGalleryCategory('system', event)">System & Monet (5)</button>
      <button class="filter-pill-btn gallery-filter" onclick="filterGalleryCategory('smarttube', event)">SmartTube 4K (7)</button>
      <button class="filter-pill-btn gallery-filter" onclick="filterGalleryCategory('livetv', event)">Live TV Guide (5)</button>
      <button class="filter-pill-btn gallery-filter" onclick="filterGalleryCategory('hotstar', event)">Disney+ Hotstar (5)</button>
      <button class="filter-pill-btn gallery-filter" onclick="filterGalleryCategory('castle', event)">Castle TV Movies (5)</button>
      <button class="filter-pill-btn gallery-filter" onclick="filterGalleryCategory('tools', event)">Cast & Diagnostics (3)</button>
    </div>

    <div class="gallery-grid" id="gallery-grid">
      <!-- Dynamically injected gallery cards -->
    </div>'''

    content = content.replace(old_gallery_section, new_gallery_section)

    # 6. Update Lightbox Header with Counter
    old_lightbox_hdr = '''      <div class="lightbox-header">
        <div class="lightbox-title" id="lightbox-title">Interface Title</div>
        <button class="lightbox-close-btn" onclick="closeLightbox(event)">✕</button>
      </div>'''

    new_lightbox_hdr = '''      <div class="lightbox-header">
        <div style="display:flex; align-items:center; gap:12px; flex-wrap:wrap;">
          <div class="lightbox-title" id="lightbox-title">Interface Title</div>
          <span id="lightbox-counter" class="pill" style="font-size:11px; padding:2px 8px; border-color:rgba(56,189,248,0.4); color:#38bdf8;">1 / 30</span>
        </div>
        <button class="lightbox-close-btn" onclick="closeLightbox(event)">✕</button>
      </div>'''

    content = content.replace(old_lightbox_hdr, new_lightbox_hdr)

    # 7. Replace JavaScript data and functions
    # Locate from `// Comprehensive Database of All 13 Interfaces` to `// Voice Commands Filter Table`
    js_data_str = json.dumps(interfaces, indent=4)
    
    new_script_block = f'''    // Comprehensive Database of All 30 Interfaces
    const interfacesData = {js_data_str};

    let currentTabIndex = 0;
    let currentFilteredList = [...interfacesData];
    let currentCategory = 'all';
    let currentGalleryCategory = 'all';

    // Initialize UI on load
    document.addEventListener('DOMContentLoaded', () => {{
      renderTabs();
      renderGallery();
      switchTab(0);
    }});

    // Render Tab Buttons
    function renderTabs() {{
      const tabBar = document.getElementById('tab-bar');
      tabBar.innerHTML = '';

      currentFilteredList.forEach((item, index) => {{
        const btn = document.createElement('button');
        btn.className = `tab-btn ${{index === 0 ? 'active' : ''}}`;
        btn.setAttribute('onclick', `switchTab(${{index}})`);
        const labelText = item.tabLabel || item.title.split(' ').slice(0, 2).join(' ');
        btn.innerHTML = `
          <span>${{labelText}}</span>
          <span class="tab-badge">${{item.badge}}</span>
        `;
        tabBar.appendChild(btn);
      }});
    }}

    // Filter Gallery Category
    function filterGalleryCategory(category, evt) {{
      currentGalleryCategory = category;
      const pills = document.querySelectorAll('.gallery-filter');
      pills.forEach(pill => pill.classList.remove('active'));
      if (evt && evt.target) {{
        evt.target.classList.add('active');
      }}
      renderGallery();
    }}

    // Render Visual Gallery Grid
    function renderGallery() {{
      const grid = document.getElementById('gallery-grid');
      grid.innerHTML = '';

      const list = currentGalleryCategory === 'all' 
        ? interfacesData 
        : interfacesData.filter(item => item.category === currentGalleryCategory);

      list.forEach((item) => {{
        const globalIndex = interfacesData.findIndex(i => i.id === item.id);
        const card = document.createElement('div');
        card.className = 'gallery-card';
        card.setAttribute('onclick', `openLightbox(${{globalIndex}})`);
        card.innerHTML = `
          <div class="gallery-thumb-wrap">
            <img class="gallery-thumb" src="${{item.img}}" alt="${{item.title}}" loading="lazy">
            <span class="gallery-card-badge">${{item.badge}}</span>
          </div>
          <div class="gallery-card-body">
            <div>
              <div class="gallery-card-title">${{item.title}}</div>
              <div class="gallery-card-desc">${{item.shortDesc}}</div>
            </div>
            <div class="gallery-card-footer">
              <span>${{item.tag.replace('MODE: ', '')}}</span>
              <span class="gallery-card-action">View Fullscreen ↗</span>
            </div>
          </div>
        `;
        grid.appendChild(card);
      }});
    }}

    // Filter Showcase Category
    function filterShowcaseCategory(category, evt) {{
      currentCategory = category;
      
      // Update filter pills
      const pills = document.querySelectorAll('.filter-pills-row:first-of-type .filter-pill-btn, .filter-pills-row:not([style*="margin-top"]) .filter-pill-btn');
      pills.forEach(pill => pill.classList.remove('active'));
      if (evt && evt.target) {{
        evt.target.classList.add('active');
      }}

      if (category === 'all') {{
        currentFilteredList = [...interfacesData];
      }} else {{
        currentFilteredList = interfacesData.filter(item => item.category === category);
      }}

      renderTabs();
      if (currentFilteredList.length > 0) {{
        switchTab(0);
      }}
    }}

    // Switch Showcase Tab
    function switchTab(index) {{
      if (!currentFilteredList[index]) return;
      currentTabIndex = index;
      const data = currentFilteredList[index];

      // Update Tab Button styles
      const buttons = document.querySelectorAll('.tab-btn');
      buttons.forEach((btn, idx) => {{
        if (idx === index) {{
          btn.classList.add('active');
          btn.scrollIntoView({{ behavior: 'smooth', block: 'nearest', inline: 'center' }});
        }} else {{
          btn.classList.remove('active');
        }}
      }});

      // Update Showcase Display
      const img = document.getElementById('display-img');
      img.style.opacity = '0';
      setTimeout(() => {{
        img.src = data.img;
        img.alt = data.title;
        img.style.opacity = '1';
      }}, 150);

      document.getElementById('display-tag').textContent = data.tag;
      document.getElementById('display-title').textContent = data.title;
      document.getElementById('display-desc').textContent = data.desc;

      // Update Features
      const featureList = document.getElementById('display-features');
      featureList.innerHTML = '';
      data.features.forEach(feat => {{
        const li = document.createElement('li');
        li.className = 'feature-item';
        li.innerHTML = `
          <div class="feature-icon">✓</div>
          <div class="feature-text">
            <strong>${{feat.strong}}</strong>
            <span>${{feat.desc}}</span>
          </div>
        `;
        featureList.appendChild(li);
      }});

      // Update Tags
      const tagsContainer = document.getElementById('display-tags');
      tagsContainer.innerHTML = '';
      data.tags.forEach(tag => {{
        const span = document.createElement('span');
        span.className = 'tech-tag';
        span.textContent = tag;
        tagsContainer.appendChild(span);
      }});
    }}

    // Lightbox Modal Functions
    let currentLightboxIndex = 0;

    function openLightbox(index) {{
      currentLightboxIndex = index;
      const data = interfacesData[index];
      const modal = document.getElementById('lightbox-modal');
      const img = document.getElementById('lightbox-img');
      const title = document.getElementById('lightbox-title');
      const tag = document.getElementById('lightbox-tag');
      const counter = document.getElementById('lightbox-counter');

      img.src = data.img;
      title.textContent = data.title;
      tag.textContent = `${{data.tag}} • ${{data.tags.join(' • ')}}`;
      if (counter) {{
        counter.textContent = `${{index + 1}} / ${{interfacesData.length}}`;
      }}

      modal.classList.add('active');
      document.body.style.overflow = 'hidden';
    }}

    function openLightboxFromShowcase() {{
      const data = currentFilteredList[currentTabIndex];
      const globalIndex = interfacesData.findIndex(item => item.id === data.id);
      openLightbox(globalIndex !== -1 ? globalIndex : 0);
    }}

    function closeLightbox(e) {{
      if (e) e.stopPropagation();
      const modal = document.getElementById('lightbox-modal');
      modal.classList.remove('active');
      document.body.style.overflow = '';
    }}

    function prevLightbox() {{
      currentLightboxIndex = (currentLightboxIndex - 1 + interfacesData.length) % interfacesData.length;
      openLightbox(currentLightboxIndex);
    }}

    function nextLightbox() {{
      currentLightboxIndex = (currentLightboxIndex + 1) % interfacesData.length;
      openLightbox(currentLightboxIndex);
    }}

    // Keyboard Shortcuts for Lightbox (Escape, ArrowLeft, ArrowRight)
    document.addEventListener('keydown', (e) => {{
      const modal = document.getElementById('lightbox-modal');
      if (!modal.classList.contains('active')) return;

      if (e.key === 'Escape') closeLightbox();
      if (e.key === 'ArrowLeft') prevLightbox();
      if (e.key === 'ArrowRight') nextLightbox();
    }});'''

    # Pattern replacement for the script section
    pattern = r'    // Comprehensive Database of All 13 Interfaces[\s\S]*?    // Keyboard Shortcuts for Lightbox \(Escape, ArrowLeft, ArrowRight\)[\s\S]*?\}\);'
    match = re.search(pattern, content)
    if not match:
        print(f'ERROR: Script block regex did not match in {filepath}')
        return False
    
    content = content[:match.start()] + new_script_block + content[match.end():]

    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f'Successfully updated {filepath} (len: {len(content)})')
    return True

if __name__ == '__main__':
    for p in [r'd:\jio stb\voice_assistant_showcase.html', r'd:\jio stb\index.html']:
        update_file(p)
