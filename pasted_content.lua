وش رايك فيه تعبت فيه وش التحسينات الي تقترحها --!
--  سرقة بيضة :: جمع تلقائي  (المصدر الكامل)
--  ضع 107778070777162
--
--  الدورة:  سرقة بيضة من المنطقة -> العودة إلى القاعدة ركضًا -> وضع البيضة -> تفريخها -> وضع الحيوان الأليف
--         -> بيع الحيوان الأليف الأقل ربحًا -> الركض على جهاز الجري لزيادة Speed -> تكرار الدورة
--
--    steal   = تشغيل fireproximityprompt(prompt "CarryAreaEgg")  على مسافة 8 studs
--    claim   = المشي/الانتقال الفوري إلى منطقة PetArea في plot الخاص بك -> الحصول على أداة البيضة
--    place   = Eggs: RequestPlaceEgg { Uid, LocalCFrame }   (محلي بالنسبة إلى CenterPoint)
--    hatch   = Eggs: RequestHatchEgg(uid) -> RequestCompleteHatchEgg(uid)
--    equip   = ActiveAssets: RequestEquip(uid)
--    sell    = ActiveAssets: RequestSell(uid)
--    speed   = الوقوف على plot.TreadmillBottom  (+20 Speed/ثانية لكل multiplier لجهاز الجري)
--
--  معادلة الأرباح (تم التحقق منها، نسبة الخطأ 0.00% مع 13 حيوانًا أليفًا):
--    MoneyPerSecond = EarningRate(الفئة) * Scale^1.85 * معامل Mutation
--
--  طريقة الاستخدام (نقرة واحدة للإنهاء):
--    ما عليك سوى تحميل هذا الملف وسيبدأ التشغيل - الإعداد الافتراضي هو الإعداد المسبق "balanced" + AutoStart
--    للتعديل: عيّن _G.EggConfig = { ... } أولًا، ثم حمّل هذا الملف
--    أو استخدم egg_run.lua المُجهز مسبقًا (ملف واحد، اضغط Execute للإنهاء)
--
--    أزرار اللوحة:  PAUSE/START  ·  MODE (تبديل وضع الحركة)  ·  STOP    (يمكنك سحب اللوحة لتغيير مكانها)
--    مفاتيح الاختصار:    F2 = إيقاف/استئناف · F3 = تبديل وضع الحركة · F4 = إخفاء/إظهار اللوحة
--
--    _G.EggStart()          = بدء/استئناف
--    _G.EggPause()          = تبديل حالة الإيقاف المؤقت
--    _G.EggMode("walk")     = تغيير وضع الحركة فورًا (من دون قيمة = الانتقال إلى الوضع التالي بالتتابع)
--    _G.EggSet{ ChainGrab = 8 }  = تعديل config أثناء التشغيل
--    _G.EggGoTo(Vector3)    = يأمر بالتحرك إلى نقطة باستخدام mover نفسه الذي تستخدمه المزرعة
--    _G.EggRelease()        = يعيد حالة الشخصية فورًا (في حال علقت ولم تعد قادرة على المشي)
--    _G.EggStop()           = يوقف السكربت
--
--  وضع الحركة (CFG.MoveMode):
--    "humtween" <<< الافتراضي - tween CFrame + تبديل Humanoid بنسخة مستنسخة جديدة
--                  لا يستخدم anchor إطلاقًا (anchor هو سبب طرد BAC لوضع tween القديم)
--                  التخلّص من Humanoid القديم = قطع الاتصالات/الحالات المرتبطة به
--                  WalkSpeed = 0 أثناء الانزلاق + تصفير Assembly velocity في كل مرحلة
--    "walk"      - المشي فعليًا باستخدام MoveTo  الأكثر أمانًا والأبطأ (= MoveFallback)
--    "tween"     - الطريقة القديمة باستخدام anchor  **طرد BAC بها بالفعل (Error 267)**
--    "warp"      - الانتقال الفوري إلى موقع آخر  **يؤدي إلى القتل (Health = -1000)**  لا تستخدمه
--    عند الإرجاع إلى الخلف/الموت، يخفض السكربت السرعة تلقائيًا وينتقل إلى MoveFallback
--
--  احتياطات هذه اللعبة (اكتُشفت أثناء الاختبار):
--    * يُمنع تمامًا "الانتقال الفوري إلى موقع آخر" (تعيين hrp.CFrame لمسافات بعيدة دفعة واحدة)
--      اختُبرت جميع الطرق: إرجاع إلى القاعدة أولًا، ثم القتل (Health = -1000)
--      حتى عند خفض السرعة لتساوي WalkSpeed تمامًا، ستموت اللعبة لأنها ترصد "الانتقال الفوري إلى موقع آخر"
--      تجاوز AssemblyLinearVelocity نحو ضعفي الحد يؤدي إلى القتل أيضًا
--      -> لذلك يستخدم السكربت tween للانزلاق المستمر على مراحل قصيرة مع الالتصاق بالأرض
--         السرعة مرتبطة بـ WalkSpeed الفعلي (TweenSpeedMul)، وليست غشًا للسرعة
--    * يجب إيقاف ControlModule قبل الأمر MoveTo، وإلا فسيُرسل Move(0,0,0)
--      في كل إطار، فلا تتجاوز سرعة المشي ~4 studs/s بدلًا من 142
--    * عند الموت "لا تعاود الظهور" - يجب الخروج ثم الدخول إلى اللعبة مجددًا فقط
--    * في دورة إعادة ضبط المنطقة (ليلًا/نهارًا)، يتغير الخادم كل بضع دقائق = تُمسح VM
--      لمتابعة التشغيل تلقائيًا، اضبط SourceUrl وفعّل SurviveTeleport
--=====================================================================

--=====================================================================
local DEFAULTS = {
    ----------------------------------------------------------------
    -- المنطقة التي سيُذهب إليها للسرقة
    ----------------------------------------------------------------
    -- "ALL"          = كل المناطق التي يمكن الهرب فيها في الوقت المناسب وفق Speed الحالي
    -- "Forest"       = استهداف منطقة واحدة
    -- {"Forest","Lake"} = اختيار عدة مناطق
    --
    -- أسماء جميع المناطق (مرتبة حسب سرعة guard من الأبطأ إلى الأسرع):
    --   Forest 16 · Lake 35 · Desert 62 · Jungle 82 · Snow 98
    --   Volcano 113 · Abyss Ocean 130 · Prehistoric 152 · Cosmic 200
    --   Cherry Blossom 222 · Titan Temple 229.5   <- منطقة جديدة في v447
    Area = "ALL",

    -- true  = لا تدخل منطقة يكون guard فيها أسرع منا (آمن - موصى به)
    -- المناطق مرتبة في خط مستقيم على محور X من الأسهل إلى الأصعب (Forest 600 -> Cherry Blossom 3928)
    -- للوصول إلى منطقة بعيدة = يجب المرور بكل المناطق السابقة؛ وسيتمكن guard الأسرع منا من اللحاق بنا
    -- بما أن المناطق مرتبة حسب سرعة guard، فإن "المنطقة المقصودة آمنة" = "الطريق إليها آمن"
    RespectGuardSpeed = true,
    -- يجب أن تكون السرعة >= guard * هذه القيمة حتى نجرؤ على دخول تلك المنطقة
    -- 0.85 = اقبل الدخول حتى لو كانت سرعتك أقل قليلًا من guard (guard نائم، ويتأخر في الاستيقاظ، لذا يتوفر وقت كافٍ للهروب)
    -- أسهل منطقة (Forest) يمكن دخولها دائمًا مهما كانت سرعتك - يجب أن تبدأ الحسابات الجديدة من هنا
    SpeedSafety = 0.85,

    ----------------------------------------------------------------
    -- الحركة
    ----------------------------------------------------------------
    -- "walk"  = المشي الفعلي باستخدام MoveTo  دون لمس CFrame/Anchor  <<< الخيار الافتراضي الأكثر أمانًا
    --           واجهة API عادية، لا يرصدها الخادم، ويمكن تشغيلها مدة طويلة دون طردك
    -- "tween" = تثبيت Anchor + كتابة CFrame في كل إطار  **تسبب بالفعل في طرد BAC (Error 267)**
    -- "warp"  = الانتقال الفوري إلى الموقع  **يؤدي إلى القتل (Health = -1000)**
    -- زيادة السرعة دون رصد = رفع WalkSpeed عبر التدريب على جهاز الجري
    -- "humtween" = تحريك CFrame باستمرار + تبديل Humanoid بآخر مستنسخ حديثًا  <<< الخيار الافتراضي الجديد
    --              لا يتم تثبيت الشخصية إطلاقًا (التثبيت هو ما تسبب في طرد BAC لوضع tween القديم)
    --              استنسخ Humanoid جديدًا وتخلّص من القديم = قطع الاتصالات/الحالات التي يراقبها نظام الكشف
    --              WalkSpeed = 0 أثناء الانزلاق + تصفير Assembly velocity في كل مرحلة
    MoveMode = "humtween",
    -- عند رصدك/دفعك بعيدًا/موتك، انتقل إلى هذا الوضع بدلًا من ذلك بشكل دائم
    MoveFallback = "walk",
    MoveTimeout = 60,           -- أقصى مدة بالثواني للوصول إلى الوجهة قبل الاستسلام
    ArriveTol = 5,              -- يُعدّ الوصول عند بقاء كمّية من studs؟
    Pathfind = true,            -- عند الاصطدام بجدار، احسب مسارًا التفافيًا تلقائيًا (وضع walk)
    WarpSettle = 0.35,          -- انتظر ساكنًا بعد الوصول إلى الوجهة، قبل الضغط على الزر

    -- إعدادات وضع tween
    TweenStep = 12,             -- طول كل مقطع (الأقصر = ثبات أفضل على الأرض)

    -- مضاعف من WalkSpeed الفعلي — تم قياسه على الخادم (حساب جديد walk 16):
    --   1x = 396 studs من دون أن يتم إرجاعك إطلاقًا، نجاة
    --   2x = 756 studs من دون أن يتم إرجاعك إطلاقًا، نجاة   <- الحد الأقصى الذي لا يزال آمنًا
    --   3x = تموت خلال 4 ثوانٍ                <- لا تتجاوز هذا الحد
    -- القيمة الافتراضية 1.5 لإبقاء هامش احتياطي (قد يتذبذب ping)
    TweenSpeedMul = 1.5,
    TweenMaxSpeed = 0,          -- الحد الأقصى المطلق للسرعة بوحدة studs/s  0 = بلا حد
                                -- إذا كانت WalkSpeed عالية جدًا وتعرّضت للقتل، فأدخل رقمًا لتحديد الحد بنفسك
    TweenClimb = 6,             -- أقصى عدد من studs يمكن الصعود أو الهبوط بها في كل مقطع
    TweenRollbackLimit = 3,     -- عدد مرات الإرجاع المتتالية قبل التحويل إلى وضع walk

    -- إعدادات وضع humtween (الوضع الافتراضي)
    -- السرعة بوحدة studs/s:  0 = تُحسب من WalkSpeed الفعلية * HumTweenSpeedMul (آمن، ومرتبط بالإحصاءات الفعلية)
    --                    أدخل رقمًا مباشرةً، مثل 450 = فرض سرعة ثابتة (أقوى وأكثر خطورة)
    HumTweenSpeed = 0,
    HumTweenSpeedMul = 2.0,     -- مضاعف من WalkSpeed الفعلي (2x = الحد الأقصى الذي قيس وثبتت النجاة عنده في هذه اللعبة)
    HumTweenMaxSpeed = 0,       -- الحد الأقصى المطلق بوحدة studs/s  0 = بلا حد
    HumTweenStep = 18,          -- طول كل مقطع (يمكن أن يكون أطول من وضع tween القديم، لأنه لا يستخدم anchor)
    HumTweenClimb = 8,          -- أقصى عدد من studs يمكن الصعود أو الهبوط بها في كل مقطع
    HumTweenGround = true,      -- أطلق ray لاتباع الأرض في كل مقطع (إيقافه = التحرك مباشرةً في خط مستقيم، وهو أخطر)
    HumTweenHover = 3.2,        -- عدد studs للتحليق فوق الأرض
    HumTweenRecloneEvery = 0,   -- أنشئ نسخة من Humanoid جديد كل كم مقطع (0 = إنشاء نسخة مرة واحدة لكل رحلة)
    HumTweenRollbackLimit = 3,  -- عدد مرات الإرجاع المتتالية قبل التحويل إلى MoveFallback

    -- يُستخدم فقط عندما تكون MoveMode = "warp"
    Step = 50,
    Gap = 0.07,
    GroundSnap = true,
    HopTimeout = 300,

    ----------------------------------------------------------------
    --دورة السرقة
    ----------------------------------------------------------------
    ----------------------------------------------------------------
    -- نقطة وسطية (مرّ بها قبل الخروج لجمع البيض في كل مرة)
    ----------------------------------------------------------------
    -- اخرج من القاعدة وانطلق مباشرة نحو البيض، فسيقطع المسار المنطقة بشكل مائل
    -- ما يجعل tween يلامس عائقًا/يدخل منطقة guard أبكر مما يلزم
    -- مرّ بالنقطة الوسطية أولًا ثم انطلق نحو البيض = المسار نفسه في كل جولة، ويمكن توقّعه
    -- اكتب Vector3 أو {x, y, z} · false = إيقاف (الاندفاع مباشرة بالطريقة السابقة)
    MidPoint = { 547, 71, -362 },
    MidPointTol = 12,           -- إذا كنت أقرب إلى النقطة الوسطية من هذه المسافة، فاعتبر أنك وصلت ولا تمرّ بها مجددًا
    MidPointHome = false,       -- true = مرّ بالنقطة الوسطية أيضًا في طريق العودة إلى القاعدة

    -- true  = اسرق باستخدام remote نفسه الذي يستدعيه الزر داخل اللعبة (أسرع، ولا حاجة لانتظار hold لمدة 1.2 ثانية)
    -- false = اضغط زر ProximityPrompt بالطريقة المعتادة فقط
    -- على أي حال، ستظل تمشي نحو البيض أولًا، لأن الخادم على الأرجح يتحقق من المسافة
    StealViaRemote = true,

    ChainGrab = 5,              -- عدد البيضات التي تسرقها في كل جولة قبل العودة إلى العمل في القاعدة
    GrabTimeout = 6,            -- أقصى مدة انتظار لحالة "กำลังถือ" بالثواني
    ClaimTimeout = 14,           -- أقصى مدة انتظار لحالة "ส่งเข้าฐานแล้ว" بالثواني
    LoopDelay = 0.5,            -- استراحة بين الجولات
    RetryGrab = 2,              -- عدد مرات الضغط على زر السرقة مجددًا إذا فشلت المحاولة

    ----------------------------------------------------------------
    -- العمل في القاعدة
    ----------------------------------------------------------------
    AutoStart = true,
    AutoPlace = true,           -- ضع البيض المسروق في الحظيرة
    AutoHatch = true,           -- فقّس البيض الذي اكتملت مدة احتضانه
    AutoEquip = true,           -- ضع الحيوانات الأليفة التي فقست في الحظيرة
    AutoSell = true,            -- بِع الحيوانات التي تدرّ مالًا أقل عند امتلاء الحظيرة
    AutoClaimOffline = true,    -- اجمع الأموال المتراكمة دون اتصال عند دخول اللعبة
    TendEvery = 3,              -- نفّذ أعمال القاعدة كل كم جولة سرقة؟

    ----------------------------------------------------------------
    -- الترقيات (تُشترى بأموال حقيقية)
    ----------------------------------------------------------------
    AutoUpgrade = true,         -- المفتاح الرئيسي لجميع الترقيات
    UpgradeEvery = 5,           -- حاول الترقية كل كم جولة؟

    --ترقية جهاز الجري = الحصول على Speed أعلى = دخول مناطق جيدة (أفضل قيمة مقابل التكلفة)
    -- Lv1 x2 · Lv2 x5 · Lv3 x12 · Lv4 x30 · Lv5 x80 · Lv6 x100
    -- Lv7 $75B x200 · Lv8 $2T x500 · Lv9 $50T x1000 · Lv10 $1000T x2000
    UpgradeTreadmill = true,
    MaxTreadmillPrice = 0,      --الحد الأقصى للسعر في كل مرة  0 = بلا حد (ترقية بقدر ما تملك من المال)

    --ترقية الحظيرة = إتاحة وضع عدد أكبر من الحيوانات الأليفة  مكلفة جدًا، لذا فهي معطّلة
    UpgradePen = false,
    MaxPenPrice = 0,

    ----------------------------------------------------------------
    --سياسة البيع
    ----------------------------------------------------------------
    --يُمنع بيع الحيوانات التي تحقق هذا المقدار من المال أو أكثر
    --   يمكن إدخال اختصارات: "10M" · "20b" · "9.9t" · 10000000 · "1,500,000"
    --   k = ألف · m = مليون · b = مليار · t = تريليون · q = كوادريليون
    --   0 = تجاهل السعر، والبيع حسب الترتيب فقط (يُباع الحيوان الأقل ربحًا أولًا)
    KeepAbove = 0,
    KeepExtra = 0,              --عدد الخانات الفارغة التي يجب إبقاؤها في الحظيرة
    SellBackpack = true,        --بيع الحيوانات الأليفة في الحقيبة التي تكون أسوأ من آخر حيوان في الحظيرة أيضًا

    --لا تخرج لجمع البيض الذي يقل ربحه عن هذا المقدار  اكتب القيمة بالطريقة نفسها التي تُكتب بها KeepAbove
    -- 0 = احسبها تلقائيًا (1% من أفضل حيوان تملكه)
    MinEggRate = 0,

    -- true  = اجمع دائمًا "الحيوان الأعلى ربحًا أولًا"، حتى لو كان أبعد  <<< default
    -- false = اجمع أقرب حيوان أولًا (جولات أسرع، لكن الغنائم أقل قيمة)
    PreferBest = true,

    ----------------------------------------------------------------
    --جهاز الجري (Speed)
    ----------------------------------------------------------------
    RideTreadmill = true,       --استخدم جهاز الجري عندما لا تكون Speed كافية لدخول المنطقة التالية
    TreadmillSeconds = 20,      --مدة استخدام جهاز الجري في كل مرة، بالثواني

    --كم مرة يجب أن تكون سرعتك أكبر من guard في المنطقة الأولى قبل أن تبدأ بالخروج للسرقة
    --الحساب الجديد الذي لديه walk 16 يساوي سرعة guard في Forest تمامًا؛ الخروج الآن سيؤدي إلى القبض عليك وقتلك حتمًا
    --1.15 = انتظر حتى تصبح سرعتك أعلى بنسبة 15% (يمكنك بلوغ ذلك بعد بضع ثوانٍ من التدريب على جهاز الجري)
    MinSpeedToSteal = 1.15,

    -- true = اجمع البيض دائمًا أولًا إذا وُجد بيض في منطقة يمكنك دخولها  (الأولوية لجمع البيض)
    --        لن تستخدم جهاز الجري لزيادة Speed إلا عند عدم وجود بيض لجمعه
    --يمكن دخول أسهل منطقة (Forest) دائمًا، لأن guard يبدأ ناعسًا ويستيقظ ببطء، ما يتيح فرصة لالتقاط شيء
    CollectFirst = true,
    TreadmillEvery = 10,        --استخدم جهاز الجري كل كم جولة (0 = فقط عندما لا تكون Speed كافية)
    SpeedTarget = 0,            --ارفع Speed حتى هذه القيمة ثم توقف عن الصعود إلى المسار (0 = تلقائيًا)

    ----------------------------------------------------------------
    --دورة إعادة ضبط المنطقة (ليلًا / عند إغلاق الجدار)
    ----------------------------------------------------------------
    HandleReset = true,         --عند سماع إشارة العد التنازلي، ارجع إلى القاعدة
    ResetHoldFor = 8,           --كم ثانية تنتظر بعد الرجوع إلى القاعدة؟
    ResetWaitMax = 90,          --أقصى مدة انتظار لظهور البيض مجددًا، بالثواني

    ----------------------------------------------------------------
    --أخرى
    ----------------------------------------------------------------
    ----------------------------------------------------------------
    --الإعداد المسبق 1 بنقرة واحدة  (يتجاوز DEFAULTS، لكن _G.EggConfig يتجاوزه بعد ذلك)
    ----------------------------------------------------------------
    --"safe"     = المشي الفعلي فقط، دون لمس CFrame إطلاقًا  الأبطأ والأكثر أمانًا
    --"balanced" = humtween 2x + كل شيء تلقائي            <<< default
    --"fast"     = humtween قوي (450 studs/s ثابتة) اجمع 8 بيضات في كل مرة  خطر التعرض للطرد
    --nil        = لا تستخدم إعدادًا مسبقًا، استخدم القيم الموجودة في الملف مباشرةً
    Preset = "balanced",

    ShowUI = true,              --لوحة الحالة (في وسط الشاشة)
    UIButtons = true,           --أزرار Pause / Mode / Stop على اللوحة (انقر عليها مباشرةً، لا حاجة إلى الكتابة)
    UIDraggable = true,         --يمكن سحب اللوحة ونقلها
    UIPosX = 0.5,               --0 = أقصى اليسار · 0.5 = الوسط · 1 = أقصى اليمين
    UIPosY = 0.5,               --0 = الأعلى · 0.5 = الوسط · 1 = الأسفل
    StatusTextSize = 15,
    Verbose = true,             --سجّل في console
    AntiAFK = true,
    AntiKick = true,            --اعتراض Kick من جهة client (لا يمنع server BAC - استخدم walk بدلًا منه)
    PerfMode = false,           --خفض الرسوميات
    FpsBoost = false,           --setfpscap
    FpsCap = 30,
    SurviveTeleport = true,     --تابع التشغيل تلقائيًا بعد نقلك إلى خادم آخر (يجب ضبط SourceUrl)
    SourceUrl = nil,            --مثل "https://raw.githubusercontent.com/.../steal_an_egg.lua"
}

local PRESETS = {
    safe = {
        MoveMode = "walk", MoveFallback = "walk",
        ChainGrab = 3, RespectGuardSpeed = true, SpeedSafety = 1.0,
    },
    balanced = {
        MoveMode = "humtween", MoveFallback = "walk",
        HumTweenSpeed = 0, HumTweenSpeedMul = 2.0, HumTweenStep = 18,
        ChainGrab = 5, RespectGuardSpeed = true, SpeedSafety = 0.85,
    },
    fast = {
        MoveMode = "humtween", MoveFallback = "humtween",
        HumTweenSpeed = 450, HumTweenStep = 28, HumTweenClimb = 14,
        ChainGrab = 8, RespectGuardSpeed = true, SpeedSafety = 0.7,
    },
}

local CFG = {}
for k, v in pairs(DEFAULTS) do CFG[k] = v end
--ترتيب التجاوز:  DEFAULTS  ->  PRESETS[Preset]  ->  _G.EggConfig (إعداد المستخدم هو المعتمد دائمًا)
do
    local want = (_G.EggConfig and _G.EggConfig.Preset) or DEFAULTS.Preset
    local pre = want and PRESETS[tostring(want):lower()]
    if pre then for k, v in pairs(pre) do CFG[k] = v end end
    CFG.Preset = want
end
for k, v in pairs(_G.EggConfig or {}) do CFG[k] = v end
_G.EggConfig = CFG

--=====================================================================
--  الخدمات / الحالة
--=====================================================================
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting          = game:GetService("Lighting")
local TweenService      = game:GetService("TweenService")
local StarterGui        = game:GetService("StarterGui")

local LP = Players.LocalPlayer

-- إيقاف النسخة القديمة عند إعادة التشغيل
if _G.__EGG_RUNNING then
    pcall(function() _G.EggStop() end)
    task.wait(0.4)
end
_G.__EGG_RUNNING = true

-- S = جميع الحالات (مجمّعة في جدول واحد لتجنّب تجاوز 200 متغير محلي في المقطع الرئيسي)
local S = {
    alive      = true,
    paused     = not CFG.AutoStart,
    conns      = {},
    threads    = {},
    status     = "starting",
    loops      = 0,
    stolen     = 0,
    hatched    = 0,
    sold       = 0,
    placed     = 0,
    failed     = 0,
    upgrades   = 0,
    lastUpgrade = -99,
    tiers      = nil,
    easiestGuard = nil,
    startClock = os.clock(),
    carrying   = nil,          -- سجل البيضة التي يحملها اللاعب
    carryMul   = 1,
    resetting  = false,
    resetUntil = 0,
    lastTread  = 0,
    plot       = nil,
    pen        = nil,
    origin     = nil,
    tread      = nil,
    ui         = nil,
    controlsObj  = nil,
    controlsHeld = false,
    -- humtween: حفظ الحالة الفعلية لكائن Humanoid الأصلي قبل استبداله بنسخة مستنسخة
    humLocked  = false,        -- هل قيمة WalkSpeed مضبوطة حاليًا على 0؟
    humCache   = nil,          -- { Character = c, WalkSpeed = .., JumpPower = .., ... }
    realWalk   = nil,          -- قيمة WalkSpeed الفعلية (يجب أن تقرأ واجهة المستخدم وقرارات النظام هذه القيمة، لا 0)
    humTween   = nil,          -- Tween قيد التشغيل حاليًا
    netRoot    = nil,          -- مخزن remote (Packages.Networking)
    netCache   = nil,          -- الاسم القديم -> instance
}

local function track(c) S.conns[#S.conns + 1] = c return c end
local function spawnLoop(fn)
    local t = task.spawn(function()
        while S.alive do
            local ok, err = pcall(fn)
            if not ok and CFG.Verbose then warn("[Egg] loop error: " .. tostring(err)) end
            task.wait(0.2)
        end
    end)
    S.threads[#S.threads + 1] = t
    return t
end

local function log(...)
    if not CFG.Verbose then return end
    local parts = {}
    for _, v in ipairs({ ... }) do parts[#parts + 1] = tostring(v) end
    print("[Egg] " .. table.concat(parts, " "))
end

--=====================================================================
--  الأدوات المساعدة
--=====================================================================
local U = {}

-- "10M" / "1,500,000" / 1e7  ->  عدد
function U.parseAmount(v)
    if type(v) == "number" then return v end
    if type(v) ~= "string" then return 0 end
    local s = v:gsub(",", ""):gsub("%s", "")
    local num, suf = s:match("^([%d%.]+)([%a]*)$")
    if not num then return tonumber(s) or 0 end
    local mult = ({
        k = 1e3, m = 1e6, b = 1e9, t = 1e12, q = 1e15,
        qa = 1e15, qi = 1e18, s = 1e21,
    })[suf:lower()] or 1
    return (tonumber(num) or 0) * mult
end

function U.short(n)
    n = tonumber(n) or 0
    local units = { { 1e15, "Q" }, { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } }
    for _, u in ipairs(units) do
        if n >= u[1] then return string.format("%.2f%s", n / u[1], u[2]) end
    end
    return string.format("%.0f", n)
end

function U.now() return os.clock() end

-- استدعاء RemoteFunction دون أن يتوقف إلى الأبد
--=====================================================================
--  طبقة الشبكة
--  تحديث 2026-08-31 (PlaceVersion 447): غيّرت اللعبة جميع الأسماء دفعة واحدة
--    * ReplicatedStorage.Network  ->  ReplicatedStorage.Packages.Networking
--      (الجديد ModuleScript وليس Folder، لكن FindFirstChild يعمل كما كان)
--    * تغيّر اسم remote من "Category: RequestThing"
--      إلى "RF/Category/Action" (RemoteFunction) و"RE/Category/Action" (RemoteEvent)
--    * تغيّرت أسماء الفئات: Plots->Homestead · Eggs->EggWorld
--      ActiveAssets->PenRoster · OfflineAssets->AwayEarnings · ClientCharacter->RigSync
--    * تغيّر نوع اثنين من RemoteFunction إلى RemoteEvent (لم تعد لهما قيمة مُعادة)
--      -> لذلك يقبل U.invoke/U.fire كلا النوعين، ولا حاجة إلى تعديل مواضع الاستدعاء
--
--  ما زال باقي الكود يستدعيها باستخدام "الاسم القديم"، ويتولى هذا الجدول تحويله
--إذا تراجع إصدار اللعبة (أو كان الخادم قديماً)، فسيبحث resolver عن الطريقة القديمة تلقائياً أيضاً
--=====================================================================
local NET = {
    ["Plots: RequestState"]                  = "RF/Homestead/AskState",
    ["Plots: RequestBaseUpgrade"]            = "RE/Homestead/AskBaseTierRaise",
    ["Eggs: RequestAreaEggSnapshot"]         = "RF/EggWorld/AskFieldEggSnapshot",
    ["Eggs: RequestRuntimeSnapshot"]         = "RF/EggWorld/AskLiveSnapshot",
    ["Eggs: RequestAreaEggCarry"]            = "RF/EggWorld/AskFieldEggCarry",
    ["Eggs: RequestPlaceEgg"]                = "RF/EggWorld/AskPlaceEgg",
    ["Eggs: RequestHatchEgg"]                = "RF/EggWorld/AskHatch",
    ["Eggs: RequestCompleteHatchEgg"]        = "RF/EggWorld/AskFinishHatch",
    ["ActiveAssets: RequestRuntimeSnapshot"] = "RF/PenRoster/AskLiveSnapshot",
    ["ActiveAssets: RequestEquipLimit"]      = "RF/PenRoster/AskWearLimit",
    ["ActiveAssets: RequestEquip"]           = "RF/PenRoster/AskWear",
    ["ActiveAssets: RequestSell"]            = "RF/PenRoster/AskSale",
    ["OfflineAssets: GetSummary"]            = "RF/AwayEarnings/FetchSummary",
    ["OfflineAssets: Redeem"]                = "RF/AwayEarnings/AskCollect",
    ["Treadmills: RequestUpgrade"]           = "RF/Treadmill/AskTierRaise",
    ["ClientCharacter: RequestCharacterReset"] = "RE/RigSync/AskRigWipe",
}

--مخزن remote: جرّب الجديد أولاً، ثم انتقل إلى القديم
function U.netRoot()
    if S.netRoot and S.netRoot.Parent then return S.netRoot end
    local pkg = ReplicatedStorage:FindFirstChild("Packages")
    local root = pkg and pkg:FindFirstChild("Networking")
    if not root then root = ReplicatedStorage:FindFirstChild("Network") end   --الإصدار القديم
    S.netRoot = root
    return root
end

--تحويل الاسم القديم -> instance الحقيقي (يُخزَّن مؤقتاً، فلا حاجة للبحث عنه من جديد في كل مرة)
function U.remote(name)
    S.netCache = S.netCache or {}
    local hit = S.netCache[name]
    if hit and hit.Parent then return hit end

    local root = U.netRoot()
    if not root then return nil end

    --1) الاسم الجديد وفق جدول التحويل  2) الاسم المُرسل كما هو (لاحتمال استخدام الاسم الجديد بالفعل/وجود خادم قديم)
    local found = (NET[name] and root:FindFirstChild(NET[name])) or root:FindFirstChild(name)

    --3) إذا لم يُعثر عليه بعد: ربما بدّلت اللعبة RF/RE لهذا endpoint، فجرّب الطرف الآخر أيضاً
    if not found and NET[name] then
        local alt = NET[name]:gsub("^RF/", "RE/"):gsub("^RE/", "RF/")
        found = root:FindFirstChild(alt)
    end

    S.netCache[name] = found
    if not found and CFG.Verbose then
        warn("[Egg] หา remote ไม่เจอ: " .. tostring(name) .. " -> " .. tostring(NET[name]))
    end
    return found
end

function U.invoke(name, timeout, ...)
    local remote = U.remote(name)
    if not remote then return false, "no remote " .. name end
    --endpoint الذي غيّرته اللعبة إلى RemoteEvent: إرسال فقط، بلا قيمة مُعادة
    if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
        local args0 = table.pack(...)
        pcall(function() remote:FireServer(table.unpack(args0, 1, args0.n)) end)
        return true, nil
    end
    local args = table.pack(...)
    local box = { done = false }
    task.spawn(function()
        local res = table.pack(pcall(function()
            return remote:InvokeServer(table.unpack(args, 1, args.n))
        end))
        box.done = true
        box.ok = res[1]
        box.v1, box.v2, box.v3 = res[2], res[3], res[4]
    end)
    local t0 = os.clock()
    while not box.done and os.clock() - t0 < (timeout or 8) do task.wait(0.05) end
    if not box.done then return false, "timeout" end
    if not box.ok then return false, tostring(box.v1) end
    return true, box.v1, box.v2, box.v3
end

function U.fire(name, ...)
    local remote = U.remote(name)
    if not remote then return end
    local args = table.pack(...)
    --للاحتمال أن endpoint ما زال RemoteFunction (سيؤدي إرسال FireServer إليه إلى حدوث خطأ)
    if remote:IsA("RemoteFunction") then
        task.spawn(function()
            pcall(function() remote:InvokeServer(table.unpack(args, 1, args.n)) end)
        end)
        return
    end
    pcall(function() remote:FireServer(table.unpack(args, 1, args.n)) end)
end

function U.char()
    local c = LP.Character
    if not c or not c.Parent then return nil end
    local hrp = c:FindFirstChild("HumanoidRootPart")
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return nil end
    return c, hrp, hum
end

--أثناء humtween نضبط WalkSpeed على 0، فلا تسمح للمنطق الآخر (اختيار المنطقة/جهاز المشي/UI) بقراءة هذه القيمة
--وإلا فسيظن أننا بطيئون جداً بحيث لا يمكننا دخول أي منطقة -> أعد القيمة الحقيقية المحفوظة مؤقتاً بدلاً منها
--النقطة الوسطى من config؛ يقبل كلاً من Vector3 و{x,y,z}؛ ويُعيد nil إذا كان معطّلاً
function U.midPoint()
    local v = CFG.MidPoint
    if not v or v == false then return nil end
    if typeof(v) == "Vector3" then return v end
    if type(v) == "table" then
        local x, y, z = tonumber(v[1] or v.X or v.x), tonumber(v[2] or v.Y or v.y), tonumber(v[3] or v.Z or v.z)
        if x and y and z then return Vector3.new(x, y, z) end
    end
    return nil
end

function U.walkSpeed()
    if S.humLocked and S.realWalk and S.realWalk > 0 then return S.realWalk end
    local _, _, hum = U.char()
    return hum and hum.WalkSpeed or 16
end

--=====================================================================
--ارتباطات اللعبة (directory + remotes)
--=====================================================================
--التحديث 2026-08-31 (PlaceVersion 447): نُقلت وحدات البيانات كلها إلى مواقع جديدة
--    ReplicatedStorage.Directory.*            ->  ReplicatedStorage.Data.*
--    ReplicatedStorage.Library.Modules.*      ->  ReplicatedStorage.Shared.Modules.*
--    ReplicatedStorage.Library.Client.EggCmds ->  ReplicatedStorage.Client.EggState (وتغيّرت أسماء الطرق أيضاً)
--انتبه إلى الفخ: ReplicatedStorage.Assets / .Mutations الظاهران في المستوى الأعلى هما
--    "مجلد النماذج" وليس وحدة بيانات؛ لن تحصل على شيء عند استخدام require عليهما
local G = {}
do
    --جرّب المسارات المتعددة بالترتيب، واستخدم أول ما تجده (لاحتمال وجود خادم قديم/تراجع إصدار اللعبة)
    local function tryPaths(paths, field)
        for _, path in ipairs(paths) do
            local node = ReplicatedStorage
            for seg in path:gmatch("[^%.]+") do
                node = node and node:FindFirstChild(seg)
            end
            if node and node:IsA("ModuleScript") then
                local ok, mod = pcall(require, node)
                if ok and type(mod) == "table" then
                    local v = field and mod[field] or mod
                    if type(v) == "table" then return v, path end
                end
            end
        end
        return nil
    end

    local path
    G.Assets, path = tryPaths({ "Data.Assets", "Directory.Assets" }, "Directory")
    G.Assets = G.Assets or {}
    G.Areas  = tryPaths({ "Data.Areas",  "Directory.Areas"  }, "Directory") or {}
    G.Guards = tryPaths({ "Data.Guards", "Directory.Guards" }, "Directory") or {}
    G.Mutations = tryPaths({ "Shared.Modules.Mutations", "Library.Modules.Mutations" })
    G.EggCmds   = tryPaths({ "Client.EggState", "Library.Client.EggCmds" })
    --جهاز المشي: يستخدم Directory مفتاح _id الخاص بـ config (مثل "DemonicTreadmill")
    --والـ level الحالي موجود في الحفظ، وليس على لافتة plot
    G.Tread     = tryPaths({ "Data.Treadmills", "Directory.Treadmills" })
    G.Save      = tryPaths({ "Shared.Save", "Library.Modules.Save" })

    if next(G.Assets) == nil then
        warn("[Egg] อ่านตาราง Assets ไม่ได้ - ไข่จะถูกตีมูลค่าเป็น 0 ทั้งหมด (เกมอาจอัปเดตอีกแล้ว)")
    end
    if next(G.Guards) == nil then
        warn("[Egg] อ่านตาราง Guards ไม่ได้ - จะไม่กล้าเข้าโซนไหนเลย")
    end
end

local EXP = 1.85 --أسّ Scale في معادلة الدخل (تم التحقق منه مع القيم الفعلية)

local function mutationMulti(muts)
    if not muts or next(muts) == nil then return 1 end   --فارغ = لا تستدعِه (لمنع تكرار الأخطاء)
    --v447: أُزيل GetTotalMutationsEarningMulti، والاسم الجديد هو EarningsFor
    --(يقبل المدخلات نفسها ويُعيد القيم نفسها: {"Golden","Silver"} = 2.7 · {} = 1)
    if G.Mutations then
        local fn = G.Mutations.EarningsFor or G.Mutations.GetTotalMutationsEarningMulti
        if fn then
            local ok, m = pcall(fn, muts)
            if ok and type(m) == "number" and m > 0 then return m end
        end
    end
    --القيمة الاحتياطية: تقدير يساوي 2.5 تقريباً لكل طفرة
    local n = 0
    for _ in pairs(muts) do n = n + 1 end
    return 2.5 ^ n
end

--قيمة بيضة واحدة = المال/ثانية للحيوان الأليف الذي سيفقس منها
local function eggValue(rec)
    local def = G.Assets[rec.AssetCategory]
    if not def then return 0 end
    local base = def.EarningRate or 0
    local scale = rec.AssetScale or rec.Scale or 1
    return base * (scale ^ EXP) * mutationMulti(rec.Mutations)
end

local function eggWeight(rec)
    local def = G.Assets[rec.AssetCategory]
    return (def and def.Egg and def.Egg.WeightKg) or 1
end

local function growthTime(cat)
    local def = G.Assets[cat]
    return (def and def.Egg and def.Egg.GrowthTime) or 30
end

local function guardSpeed(areaId)
    local g = G.Guards[areaId]
    return (g and g.WalkSpeed) or math.huge
end

--=====================================================================
--  PLOT  (ค้นหา plot ของตัวเอง / คอก / จุดอ้างอิง / ลู่วิ่ง)
--=====================================================================
local function resolvePlot()
    local plots = workspace:FindFirstChild("Plots")
    if not plots then return false end

    local found
    -- วิธีหลัก: ถาม server ว่า slot ไหนเป็นของเรา
    local ok, state = U.invoke("Plots: RequestState", 6)
    if ok and type(state) == "table" and type(state.OwnersBySlot) == "table" then
        for slot, owner in pairs(state.OwnersBySlot) do
            if owner == LP.UserId then
                found = plots:FindFirstChild(tostring(slot))
                break
            end
        end
    end
    -- วิธีสำรอง: อ่านชื่อบนป้าย
    if not found then
        for _, p in ipairs(plots:GetChildren()) do
            local sign = p:FindFirstChild("PlotSign")
            if sign then
                for _, d in ipairs(sign:GetDescendants()) do
                    if d:IsA("TextLabel") and d.Text == LP.Name then found = p break end
                end
            end
            if found then break end
        end
    end
    if not found then return false end

    S.plot   = found
    S.origin = found:FindFirstChild("CenterPoint")
    local tu = found:FindFirstChild("ToUpdate")
    S.pen    = tu and tu:FindFirstChild("PetArea")
    S.tread  = found:FindFirstChild("TreadmillBottom")
    if not S.origin then S.origin = S.pen end
    return S.pen ~= nil and S.origin ~= nil
end

local function homePoint()
    if S.pen then return S.pen.Position + Vector3.new(0, 4, 0) end
    if S.origin then return S.origin.Position + Vector3.new(0, 4, 0) end
    local _, hrp = U.char()
    return hrp and hrp.Position or Vector3.new(0, 50, 0)
end

--=====================================================================
--  การเคลื่อนที่
--    tween = เคลื่อนที่ต่อเนื่องทีละช่วงสั้นๆ อย่างค่อยเป็นค่อยไป เกาะพื้นตลอด  <<< default
--    walk  = เดินจริงด้วย MoveTo (ปลอดภัยที่สุด)
--    warp  = กระโดดไปยังตำแหน่งอื่น  เซิร์ฟเวอร์ตรวจจับได้และจะฆ่าทิ้ง  อย่าใช้
--=====================================================================
local M = {}

-- ค้นหาพื้นใต้จุดนั้น คืนค่า nil หากไม่พบ (เพื่อไม่ให้เผลอวางตัวลงเหว)
function M.groundY(pos)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LP.Character }
    local hit = workspace:Raycast(pos + Vector3.new(0, 50, 0), Vector3.new(0, -400, 0), params)
    return hit and (hit.Position.Y + 3.2) or nil
end

-- ปล่อยตัวกลับสู่ physics ตามปกติ
function M.unlock()
    local _, hrp = U.char()
    if hrp and hrp.Anchored then
        hrp.Anchored = false
        hrp.AssemblyLinearVelocity = Vector3.zero
    end
    if S.humLocked then M.humRestore() end
end

-- ===== ตัวเคลื่อนที่แบบ TWEEN =====
-- แบ่งเส้นทางเป็นช่วงสั้นๆ (TweenStep) แต่ละช่วง:
--   1. ยิง ray เพื่อหาพื้นที่ปลายช่วง -> ตัวจะไม่ลอยหรือจมลงพื้น
--   2. anchor ตัวไว้ แล้ว tween CFrame ไปแบบ Linear
--   3. ปลด anchor และล้างความเร็ว
-- เพราะเคลื่อนที่ต่อเนื่องทีละนิด เซิร์ฟเวอร์จึงไม่เห็นว่าเป็น "การกระโดดไปยังตำแหน่งอื่น"
-- หากถูกดีดกลับซ้ำๆ = สลับกลับไปใช้โหมดเดินเองโดยอัตโนมัติ
function M.tweenTo(target, tol)
    tol = tol or CFG.ArriveTol
    M.grabControls()
    local deadline = os.clock() + CFG.MoveTimeout
    local rollbacks, stalls = 0, 0

    while os.clock() < deadline do
        if not S.alive then M.unlock() return false end
        local _, hrp, hum = U.char()
        if not hrp or not hum or hum.Health <= 0 then M.unlock() return false end

        local delta = target - hrp.Position
        local flat = Vector3.new(delta.X, 0, delta.Z)
        if flat.Magnitude <= tol then M.unlock() return true end

        local step = math.min(CFG.TweenStep, flat.Magnitude)
        local dir = flat.Unit
        local nextPos = hrp.Position + dir * step
        local gy = M.groundY(nextPos)
        if gy then
            -- ไต่ขึ้น/ลงได้ไม่เกิน TweenClimb ต่อช่วง เพื่อป้องกันการตกลงเหวหรือทะลุภูเขา
            local dy = math.clamp(gy - hrp.Position.Y, -CFG.TweenClimb, CFG.TweenClimb)
            nextPos = Vector3.new(nextPos.X, hrp.Position.Y + dy, nextPos.Z)
        end

        local speed = math.max(8, U.walkSpeed() * CFG.TweenSpeedMul)
        local capAbs = tonumber(CFG.TweenMaxSpeed) or 0
        if capAbs > 0 then speed = math.min(speed, capAbs) end
        local dur = math.max(0.03, step / speed)
        local from = hrp.Position

        hrp.Anchored = true
        local tw = TweenService:Create(
            hrp,
            TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut),
            { CFrame = CFrame.new(nextPos, nextPos + dir) }
        )
        local done = false
        tw.Completed:Once(function() done = true end)
        tw:Play()
        local twEnd = os.clock() + dur + 0.4
        while not done and os.clock() < twEnd and S.alive do task.wait() end
        pcall(function() tw:Cancel() end)
        hrp.Anchored = false
        hrp.AssemblyLinearVelocity = Vector3.zero

        local moved = (hrp.Position - from).Magnitude
        if moved < step * 0.4 then
            rollbacks = rollbacks + 1
            stalls = stalls + 1
            if rollbacks >= CFG.TweenRollbackLimit then
                warn("[Egg] tween โดนเซิร์ฟดีดกลับ - สลับไปโหมด walk ถาวร")
                CFG.MoveMode = "walk"
                M.unlock()
                return M.walkTo(target, tol)
            end
            -- เมื่อติดกำแพง: กระโดดแล้วเคลื่อนที่ออกด้านข้าง
            if stalls % 3 == 0 then
                pcall(function() hum.Jump = true end)
                task.wait(0.15)
            end
        else
            rollbacks = 0
            stalls = 0
        end
        task.wait()
    end
    M.unlock()
    return false
end


-- ===== ตัวเคลื่อนที่แบบ HUMANOID-SWAP TWEEN  (MoveMode = "humtween")  <<< default =====
-- ต่างจากโหมด "tween" แบบเก่าตรงที่ **ไม่ anchor ตัวเลย** - การ anchor คือสิ่งที่
-- ทำให้โหมดเก่าถูก BAC เตะออก (Error 267) เพราะเซิร์ฟเวอร์เห็นพาร์ตหยุดนิ่ง แต่ตำแหน่งตัวละครเคลื่อนที่
-- วิธีนี้ใช้วิธีแทนดังนี้:
--   1. โคลน Humanoid ตัวปัจจุบันขึ้นมาใหม่ แล้วทิ้งตัวเก่า
--      -> คอนเนกชัน / สถานะ / ตัวจับที่เกาะอยู่กับ Humanoid ตัวเดิมจะขาดทั้งหมด
--      -> ใส่ Animator กลับเข้าไป ไม่อย่างนั้นอนิเมชันจะหายไปและสังเกตได้ทันที
--      -> ตั้ง BreakJointsOnDeath = false เพื่อป้องกันไม่ให้ตัวขาดเป็นชิ้นหากถูกฆ่าระหว่างทาง
--   2. أثناء التحريك، اجعل WalkSpeed = 0 -> لن تبذل الشخصية جهدًا للمشي عكس حركة tween
--      (تُخزَّن القيمة الفعلية مؤقتًا في S.realWalk، وتقرأ U.walkSpeed() منها بدلًا من ذلك)
--   3. حرّك CFrame الخاص بـ HumanoidRootPart باستخدام Linear + صفّر Assembly velocity
--      في كل مقطع -> لا تتراكم السرعة = لا يُفعَّل فحص "السرعة الزائدة" ولا تموت الشخصية عند الهبوط
-- أبقِ الحركة على مقاطع قصيرة وقريبة من الأرض، لأن فحص "القفز المكاني" في هذه اللعبة ما زال قائمًا
local HUM_PROPS = { "WalkSpeed", "JumpPower", "JumpHeight", "AutoRotate", "PlatformStand" }

-- بدّل Humanoid بنسخة مستنسخة حديثًا + اضبط WalkSpeed على 0، ثم أعد Humanoid الجديد
function M.humSwap()
    local char, hrp, hum = U.char()
    if not char or not hrp or not hum then return nil end

    -- خزّن الحالة الفعلية مؤقتًا فقط عندما لا تكون قد أُجبرت على التغيير (عند بدء الانتقال)
    if not S.humLocked or not S.humCache or S.humCache.Character ~= char then
        S.humCache = { Character = char }
        for _, prop in ipairs(HUM_PROPS) do
            pcall(function() S.humCache[prop] = hum[prop] end)
        end
        S.realWalk = S.humCache.WalkSpeed or hum.WalkSpeed
    end

    local clone
    local ok = pcall(function()
        hum.Archivable = true
        clone = hum:Clone()
        clone.BreakJointsOnDeath = false
        hum:Destroy()
        clone.Parent = char
        clone.WalkSpeed = 0
        if not clone:FindFirstChildOfClass("Animator") then
            local anim = Instance.new("Animator")
            anim.Parent = clone
        end
        -- امنع ضرر السقوط من ارتفاع عالٍ كما يفعل guardCharacter (هذا Humanoid وُلد للتو ولم يُضبط بعد)
        clone:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        clone:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    end)
    if not ok or not clone or not clone.Parent then
        warn("[Egg] humSwap ล้มเหลว - สลับไปโหมด " .. M.fallbackMode())
        S.humLocked = false
        return nil
    end

    hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
    S.humLocked = true
    return clone
end

-- أعد الحالة الفعلية إلى الشخصية. يجب استدعاء ذلك كلما انتهى التحريك، وإلا فلن يتمكن اللاعب من المشي
function M.humRestore()
    if S.humTween then
        pcall(function() S.humTween:Cancel() end)
        S.humTween = nil
    end
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        -- WalkSpeed: أعد القيمة السابقة **فقط إذا كانت ما تزال 0، وهي القيمة التي فرضناها بأنفسنا**
        -- إذا ضبطت اللعبة قيمة جديدة أثناء الانتقال (مثلًا خُفّضت السرعة بسبب حمل بيضة ثقيلة
        -- أو الحصول على تعزيز من مضمار)، فلا تستبدلها، وإلا فسنركض أسرع من القيمة التي منحها الخادم = سيتم كشفنا
        local cached = (S.humCache and S.humCache.Character == char) and S.humCache or nil
        if hum.WalkSpeed == 0 then
            local want = (cached and cached.WalkSpeed) or S.realWalk
            if want and want > 0 then pcall(function() hum.WalkSpeed = want end) end
        end
        if cached then
            for _, prop in ipairs(HUM_PROPS) do
                if prop ~= "WalkSpeed" and cached[prop] ~= nil then
                    pcall(function() hum[prop] = cached[prop] end)
                end
            end
        end
    end
    if hrp then
        hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
    end
    S.humLocked = false
end

-- وضع الرجوع الاحتياطي عند اكتشافنا. لا تُعِد "humtween" أبدًا، وإلا فسيستمر الاستدعاء إلى ما لا نهاية
-- (الإعداد المسبق "fast" يضبط MoveFallback = "humtween" - يجب التعامل مع ذلك هنا)
function M.fallbackMode()
    local f = tostring(CFG.MoveFallback or "walk"):lower()
    if f == "humtween" or f == "warp" then return "walk" end
    return f
end

-- السرعة المستخدمة في tween، بوحدة studs/s
function M.humSpeed()
    local flat = tonumber(CFG.HumTweenSpeed) or 0
    local speed
    if flat > 0 then
        speed = flat
    else
        speed = math.max(8, U.walkSpeed() * (tonumber(CFG.HumTweenSpeedMul) or 2))
    end
    local cap = tonumber(CFG.HumTweenMaxSpeed) or 0
    if cap > 0 then speed = math.min(speed, cap) end
    return speed
end

-- حرّك مقطعًا واحدًا إلى CFrame المحدد. أعد true إذا اكتمل tween بالكامل
function M.humLeg(targetCF, speed)
    local _, hrp = U.char()
    if not hrp then return false end

    hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity = Vector3.zero, Vector3.zero

    local dist = (targetCF.Position - hrp.Position).Magnitude
    local dur = math.max(0.03, dist / math.max(1, speed))
    local tw = TweenService:Create(
        hrp,
        TweenInfo.new(dur, Enum.EasingStyle.Linear),
        { CFrame = targetCF }
    )
    S.humTween = tw

    local done, state = false, nil
    tw.Completed:Once(function(st) done, state = true, st end)
    tw:Play()

    local deadline = os.clock() + dur + 0.4
    while not done and os.clock() < deadline and S.alive do task.wait() end
    if S.humTween == tw then S.humTween = nil end
    if not done then pcall(function() tw:Cancel() end) end

    -- في النهاية، اضبط CFrame بدقة لمنع تراكم الانحرافات الطفيفة
    if state == Enum.PlaybackState.Completed and hrp.Parent then
        hrp.CFrame = targetCF
    end
    hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
    return done
end

function M.humTweenTo(target, tol)
    tol = tol or CFG.ArriveTol
    M.grabControls()

    local deadline = os.clock() + CFG.MoveTimeout
    local rollbacks, legs = 0, 0
    local reclone = math.max(0, tonumber(CFG.HumTweenRecloneEvery) or 0)

    if not M.humSwap() then
        CFG.MoveMode = M.fallbackMode()
        return M.goTo(target, tol)
    end

    while os.clock() < deadline do
        if not S.alive then M.humRestore() return false end
        local _, hrp, hum = U.char()
        if not hrp or not hum or hum.Health <= 0 then M.humRestore() return false end

        local delta = target - hrp.Position
        local flat = Vector3.new(delta.X, 0, delta.Z)
        if flat.Magnitude <= tol then M.humRestore() return true end

        -- إذا استُبدل Humanoid أو فقد القفل (مثلًا عند إعادة الظهور) -> بدّله
        if hum.WalkSpeed > 0 and S.humLocked then
            if not M.humSwap() then
                CFG.MoveMode = M.fallbackMode()
                M.humRestore()
                return M.goTo(target, tol)
            end
        end

        local step = math.min(CFG.HumTweenStep, flat.Magnitude)
        local dir = flat.Magnitude > 0.05 and flat.Unit or hrp.CFrame.LookVector
        local nextPos = hrp.Position + dir * step

        if CFG.HumTweenGround then
            local gy = M.groundY(nextPos)
            if gy then
                gy = gy - 3.2 + (tonumber(CFG.HumTweenHover) or 3.2)
                local dy = math.clamp(gy - hrp.Position.Y, -CFG.HumTweenClimb, CFG.HumTweenClimb)
                nextPos = Vector3.new(nextPos.X, hrp.Position.Y + dy, nextPos.Z)
            end
        end

        local from = hrp.Position
        M.humLeg(CFrame.new(nextPos, nextPos + dir), M.humSpeed())
        legs = legs + 1

        -- استنسخ نسخة جديدة دوريًا إذا كان ذلك مضبوطًا (لن يتمكن الكاشف المرتبط بـ Humanoid من اللحاق بها)
        if reclone > 0 and legs % reclone == 0 then M.humSwap() end

        local moved = ((hrp.Parent and hrp.Position or from) - from).Magnitude
        if moved < step * 0.4 then
            rollbacks = rollbacks + 1
            if rollbacks >= (CFG.HumTweenRollbackLimit or 3) then
                warn("[Egg] humtween โดนดีดกลับ - สลับไปโหมด " .. M.fallbackMode())
                CFG.MoveMode = M.fallbackMode()
                M.humRestore()
                return M.goTo(target, tol)
            end
        else
            rollbacks = 0
        end
        task.wait()
    end

    M.humRestore()
    return false
end

-- انتقل مقطعًا تلو الآخر، وتحقق من حدوث الحركة فعلًا في كل مقطع. إذا أعادك الخادم، فقلّل المسافة
function M.warpTo(target, tol)
    tol = tol or CFG.ArriveTol
    local step = CFG.Step
    local stuck = 0
    for _ = 1, CFG.HopTimeout do
        if not S.alive then return false end
        local _, hrp, hum = U.char()
        if not hrp then task.wait(0.3) return false end

        local delta = target - hrp.Position
        if delta.Magnitude <= tol then return true end

        local hop = delta.Magnitude > step and delta.Unit * step or delta
        local from = hrp.Position
        local dest = from + hop
        if CFG.GroundSnap and math.abs(hop.Y) < step * 0.5 then
            dest = Vector3.new(dest.X, M.groundY(dest), dest.Z)
        end

        local flat = Vector3.new(delta.X, 0, delta.Z)
        if flat.Magnitude > 0.05 then
            hrp.CFrame = CFrame.new(dest, dest + flat.Unit)
        else
            hrp.CFrame = CFrame.new(dest) * (hrp.CFrame - hrp.CFrame.Position)
        end
        -- لا تدع سرعة السقوط تتراكم، وإلا فستموت عند الهبوط (هذه اللعبة لا تعيد ظهورك بعد الموت)
        hrp.AssemblyLinearVelocity = Vector3.zero
        task.wait(CFG.Gap)

        local moved = (hrp.Position - from).Magnitude
        if moved < hop.Magnitude * 0.35 then
            stuck = stuck + 1
            step = math.max(12, step - 8)          -- أعادك الخادم -> قلّل المسافة
            if stuck > 12 then
                -- ادفع الشخصية إلى الأعلى وحاول مجددًا (لتجنب العلق بالجدار)
                hrp.CFrame = hrp.CFrame + Vector3.new(0, 8, 0)
                task.wait(0.15)
                stuck = 0
                step = CFG.Step
            end
        else
            stuck = 0
            if step < CFG.Step then step = math.min(CFG.Step, step + 4) end
        end
    end
    return false
end

-- تحكّم في ControlModule: يجب تعطيل إدخال اللاعب أولًا، وإلا فسيُرسل أوامر
-- استدعِ Humanoid:Move(0,0,0) في كل إطار لمسح MoveTo (سرعة المشي لا تتجاوز ~4 studs/s)
function M.controls()
    if S.controlsObj then return S.controlsObj end
    local ok, pm = pcall(function() return require(LP.PlayerScripts.PlayerModule) end)
    if not ok then return nil end
    local ok2, c = pcall(function() return pm:GetControls() end)
    if ok2 then S.controlsObj = c end
    return S.controlsObj
end

function M.grabControls()
    local c = M.controls()
    if c and not S.controlsHeld then
        pcall(function() c:Disable() end)
        S.controlsHeld = true
    end
end

function M.releaseControls()
    local c = M.controls()
    if c and S.controlsHeld then
        pcall(function() c:Enable() end)
        S.controlsHeld = false
    end
end

-- امشِ مباشرةً نحو الوجهة (يُستخدم بعد pathfinding، نقطة waypoint في كل مرة)
-- أعد "stuck" إذا ظل يدفع نحو جدار دون أن يتحرك
function M.stepTo(point, tol, budget)
    local t0 = os.clock()
    local lastPos, stallAt = nil, os.clock()
    while os.clock() - t0 < (budget or 8) do
        if not S.alive then return false, "dead" end
        local _, hrp, hum = U.char()
        if not hrp then return false, "nochar" end

        local flat = Vector3.new(point.X, hrp.Position.Y, point.Z)
        if (flat - hrp.Position).Magnitude <= (tol or CFG.ArriveTol) then return true end
        hum:MoveTo(flat)

        -- عدم الحركة = الاصطدام بشيء. اقفز لتجاوزه أولًا، وإذا لم تتحرك بعد ذلك فأبلغ عن العلق
        if lastPos and (hrp.Position - lastPos).Magnitude < 1 then
            if os.clock() - stallAt > 1.0 then
                pcall(function() hum.Jump = true end)
                stallAt = os.clock()
                if os.clock() - t0 > 3 then return false, "stuck" end
            end
        else
            stallAt = os.clock()
        end
        lastPos = hrp.Position
        task.wait(0.1)
    end
    return false, "timeout"
end

-- احسب مسارًا يلتف حول العوائق باستخدام PathfindingService
function M.computePath(target)
    local _, hrp = U.char()
    if not hrp then return nil end
    local PS = game:GetService("PathfindingService")
    local ok, path = pcall(function()
        return PS:CreatePath({
            AgentRadius = 3,
            AgentHeight = 6,
            AgentCanJump = true,
            AgentCanClimb = false,
            WaypointSpacing = 8,
        })
    end)
    if not ok or not path then return nil end
    local ok2 = pcall(function() path:ComputeAsync(hrp.Position, target) end)
    if not ok2 or path.Status ~= Enum.PathStatus.Success then return nil end
    local wps = path:GetWaypoints()
    if #wps < 2 then return nil end
    return wps
end

-- امشِ فعلًا باستخدام السرعة الفعلية للشخصية (آمن، لا ارتداد ولا موت)
-- جرّب المشي مباشرةً أولًا، وإذا اصطدمت بجدار فاستدعِ pathfinding ليسلك طريقًا ملتفًا
function M.walkTo(target, tol)
    tol = tol or CFG.ArriveTol
    M.grabControls()
    local deadline = os.clock() + CFG.MoveTimeout

    while os.clock() < deadline do
        if not S.alive then return false end
        local _, hrp = U.char()
        if not hrp then return false end
        if (Vector3.new(target.X, hrp.Position.Y, target.Z) - hrp.Position).Magnitude <= tol then
            return true
        end

        -- 1) جرّب الاندفاع مباشرةً أولًا؛ فهو أسرع بكثير إذا كان الطريق خاليًا
        local ok, why = M.stepTo(target, tol, math.min(10, deadline - os.clock()))
        if ok then return true end
        if why == "dead" or why == "nochar" then return false end

        -- 2) تعذّر السير مباشرةً = يوجد جدار في الطريق؛ استخدم pathfinding للالتفاف
        if not CFG.Pathfind then return false end
        local wps = M.computePath(target)
        if not wps then
            -- تعذّر العثور على طريق: تراجع عشوائيًا ثم أعد المحاولة في المرة القادمة
            local _, h2 = U.char()
            if h2 then
                local side = h2.CFrame.RightVector * (math.random(0, 1) == 0 and 14 or -14)
                M.stepTo(h2.Position + side, 4, 2.5)
            end
        else
            for i = 2, #wps do
                if not S.alive or os.clock() >= deadline then break end
                local wp = wps[i]
                local _, h3, hum3 = U.char()
                if not h3 then return false end
                if wp.Action == Enum.PathWaypointAction.Jump then
                    pcall(function() hum3.Jump = true end)
                end
                local reached, reason = M.stepTo(wp.Position, 5, 6)
                if not reached then
                    if reason == "dead" or reason == "nochar" then return false end
                    break -- المسار غير سليم؛ أعد الحساب في المرة القادمة
                end
            end
        end
    end
    return false
end

function M.goTo(target, tol)
    local mode = CFG.MoveMode
    if mode == "warp" then return M.warpTo(target, tol) end   -- خطر
    if mode == "walk" then return M.walkTo(target, tol) end
    if mode == "tween" then return M.tweenTo(target, tol) end -- نمط anchor (تعرّض بالفعل لـ BAC)
    return M.humTweenTo(target, tol)                          -- humtween = افتراضي
end

-- مرّ بنقطة وسيطة أولًا (تخطّها إذا كنت قريبًا منها بالفعل)  يعيد true إذا لم تكن هناك حاجة للمرور بها/تم المرور بها بنجاح
-- موجود على M وليس U، لأنه يجب استدعاء M.goTo، بينما يُعرَّف local M بعد كتلة U
function M.viaMid(label)
    local mid = U.midPoint()
    if not mid then return true end
    local _, hrp = U.char()
    local tol = tonumber(CFG.MidPointTol) or 12
    if hrp and (hrp.Position - mid).Magnitude <= tol then return true end
    S.status = "المرور بنقطة المنتصف" .. (label and (" (" .. label .. ")") or "")
    return M.goTo(mid, tol)
end

function M.goHome()
    if CFG.MidPointHome then M.viaMid("home") end
    local ok = M.goTo(homePoint(), 6)
    task.wait(CFG.WarpSettle)
    return ok
end

--=====================================================================
--  بيض المناطق  (لقطة / ترتيب / اختيار الهدف)
--=====================================================================
local A = {}

function A.snapshot()
    local ok, snap = U.invoke("Eggs: RequestAreaEggSnapshot", 8)
    if not ok or type(snap) ~= "table" then return {} end
    return snap.Records or {}
end

function A.areaAllowed(areaId)
    local want = CFG.Area
    if type(want) == "table" then
        for _, a in ipairs(want) do if a == areaId then return true end end
        return false
    end
    if type(want) == "string" and want ~= "ALL" and want ~= "" then
        return want == areaId
    end
    return true
end

-- أبطأ guard في اللعبة (= منطقة البداية)
function A.easiestGuard()
    if S.easiestGuard then return S.easiestGuard end
    local best
    for id in pairs(G.Guards) do
        local g = guardSpeed(id)
        if g < math.huge and (not best or g < best) then best = g end
    end
    S.easiestGuard = best or 16
    return S.easiestGuard
end

-- هل يمكنك الهرب من guard في الوقت المناسب (مع احتساب التباطؤ أثناء حمل البيضة)؟
function A.areaSafe(areaId, carryMul)
    if not CFG.RespectGuardSpeed then return true end
    local g = guardSpeed(areaId)
    if g == math.huge then return false end

    -- أسهل منطقة يمكن دخولها دائمًا
    -- سرعة المشي للحساب الجديد WalkSpeed 16 = سرعة guard Forest تمامًا؛ وإذا حسبناها بدقة فلن يجتاز أي منطقة
    -- لكن guard يبدأ نائمًا + يستيقظ ببطء (RunBackWakeDelayRequired)، لذا يتوفر وقت لالتقاط البيضة والهرب
    if g <= A.easiestGuard() then return true end

    local mine = U.walkSpeed() * (carryMul or 1)
    return mine >= g * CFG.SpeedSafety
end

-- الحد الأدنى لقيمة البيضة التي يستحق الأمر الذهاب لجمعها
function A.minRate(ownedBest)
    local m = U.parseAmount(CFG.MinEggRate)
    if m > 0 then return m end
    return (ownedBest or 0) * 0.01
end

-- يعيد دائمًا list البيض الممكن أخذه "مرتبًا من العنصر الأعلى ربحًا -> الأدنى ربحًا"
-- يُجمع العنصر الأعلى قيمة أولًا في كل مرة، حتى لو كان أبعد
-- (عند تساوي القيمة، اختر الأقرب)
function A.candidates(ownedBest)
    local list = {}
    local floor = A.minRate(ownedBest)
    local _, hrp = U.char()
    local me = hrp and hrp.Position or Vector3.zero

    for _, rec in pairs(A.snapshot()) do
        if rec.State == "Slot" and A.areaAllowed(rec.AreaId) then
            local mul = math.clamp(1 - 0.04 * eggWeight(rec), 0.25, 1)
            if A.areaSafe(rec.AreaId, mul) then
                local val = eggValue(rec)
                if val >= floor then
                    list[#list + 1] = {
                        rec = rec,
                        value = val,
                        carryMul = mul,
                        dist = (rec.BottomCFrame.Position - me).Magnitude,
                    }
                end
            end
        end
    end

    if CFG.PreferBest == false then
        -- وضع التركيز على السرعة: اختر الأقرب أولًا
        table.sort(list, function(a, b) return a.dist < b.dist end)
    else
        table.sort(list, function(a, b)
            if a.value ~= b.value then return a.value > b.value end
            return a.dist < b.dist
        end)
    end
    return list
end

--=====================================================================
--  السرقة  (اضغط الزر CarryAreaEgg -> احملها إلى القاعدة)
--=====================================================================
local promptCache = { list = {}, at = 0 }

local function refreshPrompts()
    if os.clock() - promptCache.at < 3 and #promptCache.list > 0 then return promptCache.list end
    local list = {}
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Name == "CarryAreaEgg" then
            local p = d.Parent
            if p and p:IsA("BasePart") then list[#list + 1] = { prompt = d, part = p } end
        end
    end
    promptCache.list, promptCache.at = list, os.clock()
    return list
end

local function promptNear(pos, maxDist)
    local best, bd
    for _, e in ipairs(refreshPrompts()) do
        if e.prompt.Parent then
            local d = (e.part.Position - pos).Magnitude
            if (not bd or d < bd) then best, bd = e.prompt, d end
        end
    end
    if best and bd and bd <= (maxDist or 14) then return best, bd end
    return nil, bd
end

-- سرقة بيضة واحدة: انتقل آنيًا إلى الموقع -> اضغط الزر -> تأكد من أنك تحملها
local function stealEgg(cand)
    local rec = cand.rec
    local eggPos = rec.BottomCFrame.Position

    -- مرّ بنقطة وسيطة أولًا، ثم اندفع نحو البيضة
    M.viaMid(rec.AreaId)
    if not S.alive then return false end

    S.status = "steal " .. tostring(rec.AssetCategory) .. " @ " .. tostring(rec.AreaId)
    if not M.goTo(eggPos + Vector3.new(0, 3, 0), 4) then
        S.failed = S.failed + 1
        return false
    end
    task.wait(CFG.WarpSettle)

    for attempt = 1, math.max(1, CFG.RetryGrab) do
        if not S.alive then return false end

        -- الطريقة الأساسية: أرسل remote نفسه الذي يستدعيه الزر داخل اللعبة
        -- منقول من StarterPlayerScripts.Game.AreaEggs -> bindPrompt.Triggered:
        --     EggState.CarryFieldEgg(rec.Uid, slotKey)
        --       = AskFieldEggCarry:InvokeServer{ Uid = ..., FirstAreaSlotKey = ... }
        -- أفضل من استخدام الزر، لأن اللعبة تحسب Prompt.Enabled على جهة client فقط (ولا يراه الخادم)
        -- كما أنك لن تحتاج إلى انتظار الضغط المطوّل لمدة 1.2 ثانية  ويُستخدم FirstAreaSlotKey مع بيض «المنطقة الأولى» فقط
        -- أما البيض العادي فليس كذلك -> أرسل nil
        local carried = false
        if CFG.StealViaRemote ~= false then
            local ok, res, why = U.invoke("Eggs: RequestAreaEggCarry", 6, { Uid = rec.Uid })
            carried = ok and res and true or false
            if ok and not res and CFG.Verbose and attempt == 1 then
                log("carry remote refused:", tostring(why))
            end
        end

        --احتياطي: اضغط الزر بالطريقة القديمة (تحسبًا لتغيير remote للتوقيع مرة أخرى)
        if not carried then
            promptCache.at = 0
            local prompt = promptNear(eggPos, 16)
            if prompt then
                pcall(function() fireproximityprompt(prompt, 1) end)
            end
        end
        local t0 = os.clock()
        while os.clock() - t0 < CFG.GrabTimeout do
            if S.carrying then
                S.stolen = S.stolen + 1
                S.carryMul = S.carrying.SpeedMultiplier or cand.carryMul or 1
                log("grabbed", S.carrying.AssetCategory, "(" .. U.short(cand.value) .. "/s)")
                return true
            end
            task.wait(0.1)
        end
        --لم ينجح بعد: اقترب قليلًا وحاول مجددًا
        M.goTo(eggPos + Vector3.new(0, 2, 0), 2)
        task.wait(0.3)
    end
    S.failed = S.failed + 1
    return false
end

--احمل البيضة إلى القاعدة -> عند دخول منطقة الحظيرة، سيحوّل الخادم البيضة إلى Tool تلقائيًا
local function carryHome()
    S.status = "العودة إلى القاعدة والبيض محمول"
    M.goTo(homePoint(), 6)

    --عند الوصول إلى الحظيرة، سيخزّن الخادم البيضة تلقائيًا. انتظر فحسب الآن
    local t0 = os.clock()
    while os.clock() - t0 < CFG.ClaimTimeout do
        if not S.carrying then return true end
        task.wait(0.2)
        --لم تدخل بعد: تجوّل داخل الحظيرة تحسبًا لعدم عمل trigger (ابدأ بعد الانتظار لمدة ثانيتين)
        if os.clock() - t0 > 2 then
            M.goTo(homePoint() + Vector3.new(math.random(-6, 6), 0, math.random(-6, 6)), 4)
        end
    end
    return not S.carrying
end

--=====================================================================
--  عمل القاعدة  (وضع البيض / الفقس / وضع الحيوانات الأليفة / البيع)
--=====================================================================
local B = {}

function B.myEggRecords()
    local out = {}
    local ok, snap = U.invoke("Eggs: RequestRuntimeSnapshot", 8)
    if not ok or type(snap) ~= "table" then return out end
    for _, entry in pairs(snap) do
        if type(entry) == "table" and entry.OwnerUserId == LP.UserId then
            for uid, rec in pairs(entry.Records or {}) do out[uid] = rec end
        end
    end
    return out
end

function B.myPets()
    local out, count = {}, 0
    local ok, snap = U.invoke("ActiveAssets: RequestRuntimeSnapshot", 8)
    if not ok or type(snap) ~= "table" then return out, 0 end
    for _, entry in pairs(snap) do
        if type(entry) == "table" and entry.OwnerUserId == LP.UserId then
            for uid, rec in pairs(entry.Records or {}) do
                out[#out + 1] = { uid = uid, mps = rec.MoneyPerSecond or 0, data = rec.ItemData or {} }
                count = count + 1
            end
        end
    end
    table.sort(out, function(a, b) return a.mps > b.mps end)
    return out, count
end

function B.equipLimit()
    local ok, n = U.invoke("ActiveAssets: RequestEquipLimit", 6)
    if ok and type(n) == "number" then return n end
    return 13
end

--أدوات Tool في الحقيبة/اليد، سواء كانت بيضًا أو حيوانات أليفة
function B.tools(itemType)
    local out = {}
    local function scan(container)
        if not container then return end
        for _, c in ipairs(container:GetChildren()) do
            if c:IsA("Tool") and c:GetAttribute("ItemType") == itemType then
                out[#out + 1] = c
            end
        end
    end
    scan(LP:FindFirstChild("Backpack"))
    scan(LP.Character)
    return out
end

--اعثر على مكان فارغ في الحظيرة لوضع البيضة
function B.freeSpot(taken)
    if not S.pen or not S.origin then return nil end
    local size = S.pen.Size
    local mx = math.max(4, size.X / 2 - 5)
    local mz = math.max(4, size.Z / 2 - 5)
    for _ = 1, 60 do
        local dx = math.random(-math.floor(mx), math.floor(mx))
        local dz = math.random(-math.floor(mz), math.floor(mz))
        local world = S.pen.CFrame * CFrame.new(dx, size.Y / 2 + 1, dz)
        local clear = true
        for _, p in ipairs(taken) do
            if (p - world.Position).Magnitude < 6 then clear = false break end
        end
        if clear then return world end
    end
    return S.pen.CFrame * CFrame.new(math.random(-10, 10), size.Y / 2 + 1, math.random(-10, 10))
end

function B.placeEggs()
    if not CFG.AutoPlace then return end
    if not S.pen or not S.origin then return end

    --البيض الذي استوليْت عليه موجود في "record"، وليس كـ Tool في الحقيبة
    --(لن يصبح Tool إلا عند استدعاء RequestEquipTool - لا تحتاج إلى حمله لوضعه)
    --record الذي لم يوضع بعد = لا يحتوي على الحقل Placement
    local pending, taken = {}, {}
    for uid, rec in pairs(B.myEggRecords()) do
        if rec.Placement then
            if rec.Placement.LocalCFrame then
                taken[#taken + 1] = (S.origin.CFrame * rec.Placement.LocalCFrame).Position
            end
        else
            pending[#pending + 1] = { uid = uid, rec = rec }
        end
    end
    if #pending == 0 then return end

    for _, item in ipairs(pending) do
        if not S.alive then return end
        local world = B.freeSpot(taken)
        if world then
            local localCF = S.origin.CFrame:ToObjectSpace(world)
            local ok, res, reason = U.invoke("Eggs: RequestPlaceEgg", 8, { Uid = item.uid, LocalCFrame = localCF })
            if ok and res then
                S.placed = S.placed + 1
                taken[#taken + 1] = world.Position
                log("placed", item.rec.AssetCategory)
            elseif CFG.Verbose then
                log("place failed", item.rec.AssetCategory, tostring(reason or res))
            end
            task.wait(0.15)
        end
    end
end

function B.hatchReady()
    if not CFG.AutoHatch then return end
    local now = workspace:GetServerTimeNow()
    for uid, rec in pairs(B.myEggRecords()) do
        if not S.alive then return end
        if rec.Placement then
            local ready
            --v447: EggCmds.IsLocalEggReady -> EggState.IsReadyToHatch
            if G.EggCmds then
                local fn = G.EggCmds.IsReadyToHatch or G.EggCmds.IsLocalEggReady
                if fn then
                    local ok, r = pcall(fn, uid)
                    if ok then ready = r end
                end
            end
            if ready == nil then
                local need = growthTime(rec.AssetCategory) / math.max(0.01, rec.GrowthSpeedMultiplier or 1)
                ready = (now - (rec.Placement.PlacedAt or now)) >= need
            end
            if ready then
                local ok, res = U.invoke("Eggs: RequestHatchEgg", 8, uid)
                if ok and res then
                    task.wait(0.9)
                    local ok2, res2, _, petUid = U.invoke("Eggs: RequestCompleteHatchEgg", 8, uid)
                    if ok2 and res2 then
                        S.hatched = S.hatched + 1
                        log("hatched", rec.AssetCategory, petUid and ("-> " .. tostring(petUid):sub(1, 8)) or "")
                    end
                end
                task.wait(0.2)
            end
        end
    end
end

--قيمة الحيوانات الأليفة التي لا تزال في الحقيبة (لم توضع في الحظيرة بعد)
function B.bagPetValue(tool)
    local cat = tool:GetAttribute("Category")
    local def = G.Assets[cat]
    if not def then return 0 end
    local scale = tonumber(tool:GetAttribute("Scale")) or 1
    --السمة Mutations هي string مثل "Golden,Silver" (الفارغ = لا شيء)
    --يجب تقسيمها بنفسك إلى array من «الأسماء»
    --(تعيد ExtractMutationsFromString كائن mutation، ولا يستطيع GetTotalMutationsEarningMulti استخدامه)
    local muts = {}
    for name in tostring(tool:GetAttribute("Mutations") or ""):gmatch("[^,%s]+") do
        muts[#muts + 1] = name
    end
    return (def.EarningRate or 0) * (scale ^ EXP) * mutationMulti(muts)
end

--ضع الحيوانات الأليفة في الحظيرة + بِع الأسوأ عندما تمتلئ
function B.equipAndSell()
    local bag = B.tools("Asset")
    if #bag == 0 and not CFG.AutoSell then return end

    local pets, count = B.myPets()
    local limit = B.equipLimit() - math.max(0, CFG.KeepExtra)
    local keepAbove = U.parseAmount(CFG.KeepAbove)

    --رتّب الحيوانات الأليفة في الحقيبة: الأفضل أولًا
    table.sort(bag, function(a, b) return B.bagPetValue(a) > B.bagPetValue(b) end)

    for _, tool in ipairs(bag) do
        if not S.alive then return end
        local uid = tool:GetAttribute("UID")
        if not uid then continue end
        local val = B.bagPetValue(tool)

        if count < limit then
            if CFG.AutoEquip then
                local ok, res = U.invoke("ActiveAssets: RequestEquip", 8, uid)
                if ok and res then
                    count = count + 1
                    table.insert(pets, { uid = uid, mps = val, data = {} })
                    table.sort(pets, function(a, b) return a.mps > b.mps end)
                end
                task.wait(0.12)
            end
        elseif CFG.AutoSell then
            --الحظيرة ممتلئة: هل الحيوان الجديد أفضل من الحيوان الأخير في الحظيرة؟
            local worst = pets[#pets]
            if worst and val > worst.mps and (keepAbove <= 0 or worst.mps < keepAbove) then
                local ok, res = U.invoke("ActiveAssets: RequestSell", 8, worst.uid)
                if ok and res then
                    S.sold = S.sold + 1
                    table.remove(pets, #pets)
                    count = count - 1
                    log("sold worst", U.short(worst.mps) .. "/s  <-  " .. U.short(val) .. "/s")
                    task.wait(0.12)
                    local ok2, res2 = U.invoke("ActiveAssets: RequestEquip", 8, uid)
                    if ok2 and res2 then
                        count = count + 1
                        table.insert(pets, { uid = uid, mps = val, data = {} })
                        table.sort(pets, function(a, b) return a.mps > b.mps end)
                    end
                end
            elseif CFG.SellBackpack and worst and val <= worst.mps and (keepAbove <= 0 or val < keepAbove) then
                --الحيوان الجديد أسوأ من جميع الحيوانات في الحظيرة -> بِعه
                local ok, res = U.invoke("ActiveAssets: RequestSell", 8, uid)
                if ok and res then
                    S.sold = S.sold + 1
                    log("sold bag pet", U.short(val) .. "/s")
                end
            end
            task.wait(0.12)
        end
    end
end

function B.claimOffline()
    if not CFG.AutoClaimOffline then return end
    local ok, sum = U.invoke("OfflineAssets: GetSummary", 6)
    if ok and type(sum) == "table" and (sum.ClaimableAmount or 0) > 0 then
        U.invoke("OfflineAssets: Redeem", 8)
        log("claimed offline", U.short(sum.ClaimableAmount))
    end
end

--النقد الحالي (اقرأه من GUI لأن leaderstats لا يحتوي إلا على Money/s)
function B.cash()
    local pg = LP:FindFirstChild("PlayerGui")
    local money = pg and pg:FindFirstChild("Money")
    if not money then return 0 end
    for _, d in ipairs(money:GetDescendants()) do
        if d:IsA("TextLabel") and d.Name == "Money" then
            return U.parseAmount((d.Text or ""):gsub("%$", ""))
        end
    end
    return 0
end

--مسار الترتيب بحسب السعر: يطابق index قيمة "Level" على اللافتة تمامًا
--المشاية Lv1 x2 · Sci-Fi Lv2 x5 · Flame Lv3 x12 · Celebrity Lv4 x30
-- Lv5 Golden x80 · Lv6 The Freeze x100 · Lv7 Lucky Block x200
-- Lv8 Hacker x500 · Lv9 Demonic x1000 · Lv10 Angelic x2000
function B.treadmillTiers()
    if S.tiers then return S.tiers end
    if not G.Tread then return {} end
    local TD = G.Tread.Directory or G.Tread
    local list = {}
    for id, cfg in pairs(TD) do
        -- v447: تتطلب AskTierRaise قيمة "_id ของ config" (مثل "DemonicTreadmill")، وليس id الخاص بجهاز المشي
        list[#list + 1] = {
            id    = cfg._id or id,
            price = cfg.Price or 0,
            mult  = cfg.SpeedMultiplier or 0,
            level = cfg.UpgradeLevel,
        }
    end
    table.sort(list, function(a, b) return a.price < b.price end)
    S.tiers = list
    return list
end

-- مستوى جهاز المشي الحالي: اقرأه من بيانات الحفظ أولًا (الأدق)، ثم انتقل إلى قراءة اللافتة على plot
function B.treadLevel()
    if G.Save and G.Save.Get then
        local ok, save = pcall(G.Save.Get)
        if ok and type(save) == "table" and tonumber(save.TreadmillUpgradeLevel) then
            return tonumber(save.TreadmillUpgradeLevel)
        end
    end
    return padLevel(S.plot and S.plot:FindFirstChild("TreadmillUpgrade"))
end

-- اقرأ المستوى الحالي من اللافتة على منصة الترقية ("Level 6 > Level 7")
local function padLevel(model)
    if not model then return nil end
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("TextLabel") then
            local cur, nxt = tostring(d.Text):match("Level%s+(%d+)%s*>%s*Level%s+(%d+)")
            if cur then return tonumber(cur), tonumber(nxt) end
        end
    end
    return nil
end

function B.upgradeTreadmill()
    if not (CFG.AutoUpgrade and CFG.UpgradeTreadmill) then return end
    local cur = B.treadLevel()
    local tiers = B.treadmillTiers()
    if #tiers == 0 then return end

    -- تختار اللعبة الهدف باستخدام GetByUpgradeLevel(level + 1) -> استخدم الطريقة نفسها
    local target
    if cur and G.Tread and G.Tread.GetByUpgradeLevel then
        local ok, cfg = pcall(G.Tread.GetByUpgradeLevel, cur + 1)
        if ok and type(cfg) == "table" and cfg._id then
            target = { id = cfg._id, price = cfg.Price or 0, mult = cfg.SpeedMultiplier or 0 }
        end
    end
    -- احتياطي: تتبّع المستويات من الأرخص إلى الأغلى، واختر التالي بعد المستوى الحالي
    if not target then target = tiers[(cur and (cur + 1)) or 2] end
    if not target then return end          -- وصلت إلى النهاية

    local cap = U.parseAmount(CFG.MaxTreadmillPrice)
    if cap > 0 and target.price > cap then return end
    local cash = B.cash()
    if cash > 0 and target.price > cash then return end

    local ok, res, reason = U.invoke("Treadmills: RequestUpgrade", 8, target.id)
    if ok and res then
        S.upgrades = S.upgrades + 1
        log(("upgraded treadmill -> %s (x%s) for $%s"):format(target.id, tostring(target.mult), U.short(target.price)))
    elseif CFG.Verbose and reason then
        log("treadmill upgrade:", tostring(reason))
    end
end

function B.upgradePen()
    if not (CFG.AutoUpgrade and CFG.UpgradePen) then return end
    local pad = S.plot and S.plot:FindFirstChild("PlotUpgrade")
    local cur = padLevel(pad)
    -- اقرأ السعر من اللافتة، وإذا لم يكن لديك مال كافٍ فلا تطلق
    local cost
    if pad then
        for _, d in ipairs(pad:GetDescendants()) do
            if d:IsA("TextLabel") then
                local c = tostring(d.Text):match("^%$([%d%.,]+[kKmMbBtTqQ]?)$")
                if c then
                    local v = U.parseAmount(c)
                    if v and (not cost or v > cost) then cost = v end
                end
            end
        end
    end
    local cap = U.parseAmount(CFG.MaxPenPrice)
    if cap > 0 and cost and cost > cap then return end
    if cost and cost > B.cash() then return end

    U.fire("Plots: RequestBaseUpgrade")
    task.wait(0.5)
    local after = padLevel(pad)
    if cur and after and after > cur then
        S.upgrades = S.upgrades + 1
        log(("upgraded pen -> Level %d for $%s"):format(after, U.short(cost or 0)))
    end
end

function B.upgrade()
    if not CFG.AutoUpgrade then return end
    if (S.loops - (S.lastUpgrade or -99)) < math.max(1, CFG.UpgradeEvery) then return end
    S.lastUpgrade = S.loops
    B.upgradeTreadmill()
    B.upgradePen()
end

--=====================================================================
--  جهاز المشي  (قف عليه لزيادة Speed)
--=====================================================================
local function speedStat()
    local ls = LP:FindFirstChild("leaderstats")
    local sp = ls and ls:FindFirstChild("Speed")
    return sp and (tonumber(sp.Value) or 0) or 0
end

-- ما مقدار WalkSpeed المطلوب للوصول إلى المنطقة التالية التي لا يمكنك دخولها بعد؟
local function nextAreaNeed()
    local mine = U.walkSpeed()
    local best
    for id in pairs(G.Guards) do
        if A.areaAllowed(id) then
            local need = guardSpeed(id)
            if need > mine and (not best or need < best) then best = need end
        end
    end
    return best
end

local function rideTreadmill(seconds)
    if not S.tread then return end
    S.status = "التدريب على جهاز الجري"
    local pos = S.tread.Position + Vector3.new(0, 4, 0)
    M.goTo(pos, 5)
    local t0 = os.clock()
    while S.alive and os.clock() - t0 < seconds do
        local _, hrp = U.char()
        if hrp and (hrp.Position - pos).Magnitude > 8 then M.goTo(pos, 4) end
        task.wait(0.5)
    end
    S.lastTread = S.loops
end

-- الحساب الجديد لديه WalkSpeed بقيمة 16، أي يساوي سرعة حارس Forest تمامًا -> لن تتمكن من الهرب في الوقت المناسب وستُقبض عليك حتى الموت
-- يجب زيادة Speed لتصبح أسرع من حارس المنطقة الأولى قبل الخروج للسرقة
-- (تزداد WalkSpeed ببطء شديد مقارنة بإحصائية Speed، بنحو ~ Speed^0.165، لكنها ترتفع بسرعة في البداية
--  Speed 10 -> walk 16، وSpeed ~23 -> walk ~18؛ لا يتطلب الأمر سوى بضع ثوانٍ على جهاز المشي)
local function tooSlowToSteal()
    if not CFG.RespectGuardSpeed then return false end
    return U.walkSpeed() < A.easiestGuard() * CFG.MinSpeedToSteal
end

local function treadmillIfNeeded()
    if not CFG.RideTreadmill or not S.tread then return end
    local target = U.parseAmount(CFG.SpeedTarget)
    if target > 0 and speedStat() >= target then return end

    local need = nextAreaNeed()
    local due = CFG.TreadmillEvery > 0 and (S.loops - S.lastTread) >= CFG.TreadmillEvery
    if need or due then
        rideTreadmill(CFG.TreadmillSeconds)
    end
end

--=====================================================================
--  توصيل الأحداث  (حالة حمل البيضة / دورة إعادة ضبط المنطقة)
--=====================================================================
local function wireEvents()
    local net = ReplicatedStorage:FindFirstChild("Network")
    if not net then return end

    local carry = net:FindFirstChild("Eggs: AreaEggCarryState")
    if carry then
        track(carry.OnClientEvent:Connect(function(state)
            if type(state) == "table" and state.IsCarrying then
                S.carrying = state
                S.carryMul = state.SpeedMultiplier or 1
            else
                S.carrying = nil
                S.carryMul = 1
            end
        end))
    end

    local removed = net:FindFirstChild("Eggs: AreaEggRemoved")
    if removed then
        track(removed.OnClientEvent:Connect(function()
            promptCache.at = 0
        end))
    end

    local countdown = net:FindFirstChild("Eggs: AreaEggResetStartCountdown")
    if countdown then
        track(countdown.OnClientEvent:Connect(function(info)
            if not CFG.HandleReset then return end
            local secs = 3
            if type(info) == "table" then
                secs = tonumber(info.Seconds or info.Duration or info.Countdown) or 3
            elseif type(info) == "number" then
                secs = info
            end
            S.resetting = true
            S.resetUntil = os.clock() + secs + CFG.ResetHoldFor
            log("area reset incoming - retreating home")
        end))
    end

    -- عند ظهور الشخصية من جديد -> أعد ضبط حالة الحمل
    track(LP.CharacterAdded:Connect(function()
        S.carrying = nil
        S.carryMul = 1
        task.wait(1.5)
        pcall(resolvePlot)
    end))
end

-- أثناء إعادة ضبط المنطقة: عُد إلى القاعدة ثم انتظر حتى تظهر البيضة من جديد
local function handleReset()
    if not S.resetting then return false end
    S.status = "إعادة ضبط المنطقة - انتظار"
    M.goHome()
    while S.alive and os.clock() < S.resetUntil do task.wait(0.5) end

    -- انتظر حتى تعود البيضة بحالة Slot
    local t0 = os.clock()
    while S.alive and os.clock() - t0 < CFG.ResetWaitMax do
        local n = 0
        for _, rec in pairs(A.snapshot()) do
            if rec.State == "Slot" then n = n + 1 end
        end
        if n >= 5 then break end
        task.wait(2)
    end
    S.resetting = false
    promptCache.at = 0
    log("area reset done - resuming")
    return true
end

--=====================================================================
--  واجهة المستخدم  (لوحة الحالة في زاوية الشاشة)
--=====================================================================
local function buildUI()
    if not CFG.ShowUI then return end
    -- امسح اللوحة القديمة أولًا لمنع تداخل GUI عند تشغيل السكربت مرة أخرى
    pcall(function()
        for _, g in ipairs(game:GetService("CoreGui"):GetChildren()) do
            if g.Name == "EggFarmStatus" then g:Destroy() end
        end
    end)
    pcall(function()
        local pg = LP:FindFirstChild("PlayerGui")
        if pg then
            for _, g in ipairs(pg:GetChildren()) do
                if g.Name == "EggFarmStatus" then g:Destroy() end
            end
        end
    end)

    local gui = Instance.new("ScreenGui")
    gui.Name = "EggFarmStatus"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() gui.Parent = game:GetService("CoreGui") end)
    if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end

    -- ضعها في منتصف الشاشة (يمكن تحريكها باستخدام CFG.UIPosX / UIPosY  0.5 = المنتصف)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 300, 0, CFG.UIButtons and 194 or 158)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.new(CFG.UIPosX or 0.5, 0, CFG.UIPosY or 0.5, 0)
    frame.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
    frame.BackgroundTransparency = 0.25
    frame.BorderSizePixel = 0
    frame.Parent = gui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -16, 1, CFG.UIButtons and -50 or -16)
    label.Position = UDim2.new(0, 8, 0, 8)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.Code
    label.TextSize = CFG.StatusTextSize
    label.TextColor3 = Color3.fromRGB(235, 235, 245)
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.Text = "بدء مزرعة البيض..."
    label.Parent = frame

    -- ===== زر: اضغط للتشغيل مباشرة، ولا حاجة لكتابة أمر في console =====
    local btnPause, btnMode
    if CFG.UIButtons then
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -16, 0, 30)
        row.Position = UDim2.new(0, 8, 1, -38)
        row.BackgroundTransparency = 1
        row.Parent = frame

        local layout = Instance.new("UIListLayout")
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.Padding = UDim.new(0, 6)
        layout.Parent = row

        local function mkBtn(text, w, color, fn)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(w, -4, 1, 0)
            b.BackgroundColor3 = color
            b.BorderSizePixel = 0
            b.AutoButtonColor = true
            b.Font = Enum.Font.GothamBold
            b.TextSize = 13
            b.TextColor3 = Color3.fromRGB(245, 245, 250)
            b.Text = text
            b.Parent = row
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
            track(b.MouseButton1Click:Connect(function() pcall(fn, b) end))
            return b
        end

        btnPause = mkBtn(S.paused and "ابدأ" or "إيقاف مؤقت", 0.34, Color3.fromRGB(38, 110, 62), function(b)
            S.paused = not S.paused
            b.Text = S.paused and "ابدأ" or "إيقاف مؤقت"
            b.BackgroundColor3 = S.paused and Color3.fromRGB(38, 110, 62) or Color3.fromRGB(126, 96, 24)
            log(S.paused and "paused" or "resumed")
        end)

        btnMode = mkBtn("الوضع: " .. tostring(CFG.MoveMode), 0.42, Color3.fromRGB(40, 62, 120), function(b)
            local order = { "humtween", "walk", "tween" }
            local i = 1
            for n, m in ipairs(order) do if m == CFG.MoveMode then i = n break end end
            CFG.MoveMode = order[(i % #order) + 1]
            pcall(function() M.humRestore() end)
            b.Text = "الوضع: " .. CFG.MoveMode
            log("move mode ->", CFG.MoveMode)
        end)

        mkBtn("إيقاف", 0.24, Color3.fromRGB(130, 40, 44), function()
            _G.EggStop()
        end)
    end

    -- ===== اسحب اللوحة لتغيير مكانها =====
    if CFG.UIDraggable then
        local UIS = game:GetService("UserInputService")
        local dragging, dragStart, startPos
        track(frame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging, dragStart, startPos = true, input.Position, frame.Position
            end
        end))
        track(UIS.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType ~= Enum.UserInputType.MouseMovement
                and input.UserInputType ~= Enum.UserInputType.Touch then return end
            local d = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end))
        track(UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end))
    end

    S.ui = { gui = gui, frame = frame, label = label, btnPause = btnPause, btnMode = btnMode }
end

local function updateUI()
    if not S.ui then return end
    local mins = (os.clock() - S.startClock) / 60
    local ls = LP:FindFirstChild("leaderstats")
    local mps = ls and ls:FindFirstChild("Money/s")
    S.ui.label.Text = table.concat({
        (S.paused and "[متوقف مؤقتًا] " or "[يعمل] ") .. S.status,
        string.format("المسروق %d   المُفقّس %d   المباع %d", S.stolen, S.hatched, S.sold),
        string.format("الموضوع %d   الفاشل %d   الترقيات %d", S.placed, S.failed, S.upgrades),
        string.format("السرعة %s   سرعة المشي %.0f", U.short(speedStat()), U.walkSpeed()),
        string.format("دخل/ث %s   النقد %s",
            U.short(U.parseAmount(tostring(mps and mps.Value or 0):gsub("%$", ""))), U.short(B.cash())),
        string.format("الوضع %s%s   مدة التشغيل %.1f دقيقة",
            tostring(CFG.MoveMode), S.humLocked and "*" or "", mins),
        "F2 إيقاف/استئناف  F3 تغيير الوضع  F4 إخفاء",
    }, "\n")

    -- قد يتم تشغيل الزر بواسطة hotkey/شفرة أخرى، لذا يجب مزامنة النص ليطابق الحالة الفعلية
    if S.ui.btnPause then
        S.ui.btnPause.Text = S.paused and "ابدأ" or "إيقاف مؤقت"
        S.ui.btnPause.BackgroundColor3 = S.paused
            and Color3.fromRGB(38, 110, 62) or Color3.fromRGB(126, 96, 24)
    end
    if S.ui.btnMode then S.ui.btnMode.Text = "الوضع: " .. tostring(CFG.MoveMode) end
end

--=====================================================================
--  QoL  (منع الخمول / الأداء / hotkey)
--=====================================================================
-- منع الطرد: اعتراض :Kick() التي تُستدعى من جهة client فقط
-- **لا يمكن إيقاف الطرد من جهة الخادم (مثل BAC-2513 / Error 267)**
-- الحل الحقيقي هو MoveMode = "walk" لكي لا يتمكن الخادم من اكتشافك من البداية
local function installAntiKick()
    if not CFG.AntiKick then return end
    local g = getgenv()
    if g.__egg_antikick then return end
    local ok = pcall(function()
        local mt = getrawmetatable(game)
        local old = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local m = getnamecallmethod()
            if m == "Kick" and typeof(self) == "Instance" and self:IsA("Player") then
                warn("[Egg] blocked client-side Kick: " .. tostring((...)):sub(1, 60))
                return nil
            end
            return old(self, ...)
        end)
        setreadonly(mt, true)
    end)
    g.__egg_antikick = ok
    log("anti-kick", ok and "installed (client-side only)" or "FAILED")
end

local function setupQoL()
    installAntiKick()

    if CFG.AntiAFK then
        local ok, vu = pcall(function() return game:GetService("VirtualUser") end)
        if ok and vu then
            track(LP.Idled:Connect(function()
                pcall(function()
                    vu:CaptureController()
                    vu:ClickButton2(Vector2.new(0, 0))
                end)
            end))
        end
    end

    if CFG.FpsBoost then pcall(function() setfpscap(CFG.FpsCap) end) end

    if CFG.PerfMode then
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 1e6
            for _, d in ipairs(Lighting:GetChildren()) do
                if d:IsA("PostEffect") then d.Enabled = false end
            end
        end)
    end

    local UIS = game:GetService("UserInputService")
    track(UIS.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.KeyCode == Enum.KeyCode.F2 then
            S.paused = not S.paused
            log(S.paused and "paused" or "resumed")
        elseif input.KeyCode == Enum.KeyCode.F3 then
            _G.EggMode()
        elseif input.KeyCode == Enum.KeyCode.F4 then
            if S.ui and S.ui.frame then S.ui.frame.Visible = not S.ui.frame.Visible end
        end
    end))
end

--=====================================================================
--  SAFETY  (منع الموت - في هذه اللعبة لا تعود للحياة بعد الموت، بل عليك الخروج ثم الدخول مجددًا)
--=====================================================================
local function guardCharacter(char)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    pcall(function()
        -- إيقاف الحالة التي تسبب ضرر السقوط من مكان مرتفع
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    end)
end

local function isDead()
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health <= 0
end

-- محاولة العودة للحياة: إرسال remote reset ثم انتظار CharacterAdded
local function reviveIfDead()
    if not isDead() then return true end

    -- الموت أثناء استخدام humtween يعني أن السرعة زائدة؛ خفّضها بنفسك لتجنب الموت مجددًا
    if CFG.MoveMode == "humtween" then
        pcall(function() M.humRestore() end)
        if (tonumber(CFG.HumTweenSpeed) or 0) > 0 then
            -- السرعة ثابتة -> خفّضها إلى النصف، وإذا أصبحت أقل من 120 فتوقف عن استخدام القيمة الثابتة
            CFG.HumTweenSpeed = math.floor(CFG.HumTweenSpeed / 2)
            if CFG.HumTweenSpeed < 120 then CFG.HumTweenSpeed = 0 end
            warn(("[Egg] ตายตอน humtween - ลด HumTweenSpeed เหลือ %d (0 = ผูกกับ WalkSpeed)")
                :format(CFG.HumTweenSpeed))
        elseif (CFG.HumTweenSpeedMul or 2) > 1 then
            CFG.HumTweenSpeedMul = math.max(1, (CFG.HumTweenSpeedMul or 2) - 0.5)
            warn(("[Egg] ตายตอน humtween - ลด HumTweenSpeedMul เหลือ %.1f")
                :format(CFG.HumTweenSpeedMul))
        else
            CFG.MoveMode = M.fallbackMode()
            warn("[Egg] ตายทั้งที่ humtween 1x แล้ว - สลับไปโหมด " .. CFG.MoveMode .. " ถาวร")
        end
    elseif CFG.MoveMode == "tween" then
        if (CFG.TweenSpeedMul or 1) > 1 then
            CFG.TweenSpeedMul = math.max(1, (CFG.TweenSpeedMul or 1) - 0.5)
            warn(("[Egg] ตายตอน tween - ลด TweenSpeedMul เหลือ %.1f"):format(CFG.TweenSpeedMul))
        else
            CFG.MoveMode = "walk"
            warn("[Egg] ตายทั้งที่ tween 1x แล้ว - สลับไปโหมด walk ถาวร")
        end
    end
    pcall(function() M.unlock() end)

    S.status = "الشخصية ماتت - محاولة الإحياء"
    warn("[Egg] ตัวละครตาย - กำลังขอเกิดใหม่ (ถ้าไม่เกิดภายใน 30 วิ ให้ออกแล้วเข้าเกมใหม่)")
    -- v447: RE/RigSync/AskRigWipe ليس "طلبًا للعودة للحياة"
    -- ترسله اللعبة من Humanoid.Died بمعنى "الإبلاغ عن الموت"، مع إرسال character Model أيضًا
    -- إرساله بنفسك مرارًا لن يساعدك على العودة للحياة، وسيكون سلوكًا غير طبيعي يكتشفه الخادم -> لا ترسله
    -- في هذه اللعبة، بعد الموت لا بد من الخروج ثم الدخول مجددًا؛ ليس أمامك سوى الانتظار لعل CharacterAutoLoads يعمل
    local t0 = os.clock()
    while S.alive and os.clock() - t0 < 30 do
        task.wait(0.5)
        if not isDead() then
            guardCharacter(LP.Character)
            log("respawned")
            return true
        end
    end
    warn("[Egg] ไม่เกิดใหม่ให้ - ต้องออกแล้วเข้าเกมใหม่เอง")
    return false
end

--=====================================================================
--  الحلقة الرئيسية
--=====================================================================
local function tendBase()
    S.status = "تنفيذ مهام القاعدة"
    M.goHome()
    B.placeEggs()
    B.hatchReady()
    B.equipAndSell()
    B.upgrade()
end

local function cycle()
    S.loops = S.loops + 1

    if handleReset() then return end

    -- 1) تحقّق أولًا مما إذا كانت هناك بيضة لجمعها  <<< اجمع البيض أولًا
    local pets = B.myPets()
    local ownedBest = pets[1] and pets[1].mps or 0
    local list = A.candidates(ownedBest)

    -- لا توجد بيضات في أي منطقة يمكنك دخولها
    if #list == 0 then
        -- إذا كنت بطيئًا جدًا بحيث لا تستطيع دخول المناطق الجيدة، فانتقل عندئذٍ إلى زيادة Speed
        -- (يمكنك دائمًا دخول أسهل منطقة؛ إذا وصلت إلى هنا فهذا يعني أن بيض تلك المنطقة قد نفد/جمعه الآخرون)
        if CFG.CollectFirst and tooSlowToSteal() then
            S.status = string.format("انتظار البيض / السرعة منخفضة (المشي %.0f) - تدريب", U.walkSpeed())
        else
            S.status = "لا توجد بيضات - انتظار"
        end
        tendBase()
        if CFG.RideTreadmill and S.tread and tooSlowToSteal() then
            rideTreadmill(CFG.TreadmillSeconds)
        else
            task.wait(3)
        end
        return
    end

    if CFG.Verbose then
        local top = {}
        for i = 1, math.min(3, #list) do
            top[#top + 1] = string.format("%s %s/s", list[i].rec.AssetCategory, U.short(list[i].value))
        end
        log(("%d eggs worth taking | best: %s"):format(#list, table.concat(top, " > ")))
    end

    -- اجمع بيضة واحدة كل مرة، وتفقّد القائمة مجددًا في كل مرة
    -- (ربما أخذ شخص آخر البيض الموجود في القائمة القديمة - لتجنب الذهاب بلا جدوى)
    local grabbed, tried = 0, {}
    while grabbed < math.max(1, CFG.ChainGrab) do
        if not S.alive or S.paused or S.resetting then break end

        local cand
        for _, c in ipairs(list) do
            if not tried[c.rec.Uid] then cand = c break end
        end
        if not cand then break end
        tried[cand.rec.Uid] = true

        if stealEgg(cand) then
            if carryHome() then
                grabbed = grabbed + 1
            else
                log("claim timed out - dropping to base work")
                break
            end
        end

        if grabbed < math.max(1, CFG.ChainGrab) then
            list = A.candidates(ownedBest)
            if #list == 0 then break end
        end
        task.wait(0.1)
    end

    -- 2) العمل في القاعدة
    if grabbed > 0 or (S.loops % math.max(1, CFG.TendEvery) == 0) then
        tendBase()
    end

    -- 3) زيادة Speed
    treadmillIfNeeded()

    task.wait(CFG.LoopDelay)
end

--=====================================================================
--  BOOT
--=====================================================================
function _G.EggStop()
    S.alive = false
    _G.__EGG_RUNNING = false
    pcall(function() M.humRestore() end)        -- استعد WalkSpeed الحقيقي، وإلا فلن يتمكن اللاعب من المشي
    pcall(function() M.releaseControls() end)   -- أعد التحكم إلى اللاعب
    pcall(function() M.unlock() end)            -- لا تترك الشخصية في حالة anchored
    for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
    S.conns = {}
    if S.ui and S.ui.gui then pcall(function() S.ui.gui:Destroy() end) end
    print("[Egg] stopped")
end

function _G.EggPause(v)
    if v == nil then S.paused = not S.paused else S.paused = v and true or false end
    return S.paused
end

-- ابدأ/تابع  (زر START على اللوحة = يستدعي هذا)
function _G.EggStart()
    S.paused = false
    return true
end

-- بدّل وضع المشي  دون إدخال شيء = انتقل إلى الوضع التالي  إدخال اسم = ضبطه مباشرة
function _G.EggMode(mode)
    local order = { "humtween", "walk", "tween" }
    if mode then
        local want = tostring(mode):lower()
        -- الاسم غير الصحيح للوضع = ينتقل بصمت إلى humtween وفقًا لـ goTo، وهذا ليس ما قصده المستخدم
        if want ~= "humtween" and want ~= "walk" and want ~= "tween" and want ~= "warp" then
            warn('[Egg] ไม่รู้จักโหมด "' .. want .. '" - ใช้ได้: humtween / walk / tween / warp')
            return CFG.MoveMode
        end
        CFG.MoveMode = want
    else
        local i = 1
        for n, m in ipairs(order) do if m == CFG.MoveMode then i = n break end end
        CFG.MoveMode = order[(i % #order) + 1]
    end
    pcall(function() M.humRestore() end)
    log("move mode ->", CFG.MoveMode)
    return CFG.MoveMode
end

-- عدّل config مباشرة أثناء التشغيل  مثل _G.EggSet{ ChainGrab = 8, HumTweenSpeed = 450 }
function _G.EggSet(tbl)
    for k, v in pairs(tbl or {}) do CFG[k] = v end
    return CFG
end

-- انقل نفسك إلى النقطة المطلوبة باستخدام mover نفسه الذي تستخدمه المزرعة (للاختبار/الاستخدام اليدوي)
function _G.EggGoTo(pos, tol)
    if typeof(pos) == "CFrame" then pos = pos.Position end
    return M.goTo(pos, tol or 5)
end

-- أعد حالة الشخصية فورًا (في حال علِق النص البرمجي ولم تعد قادرًا على المشي)
function _G.EggRelease()
    pcall(function() M.humRestore() end)
    pcall(function() M.unlock() end)
    pcall(function() M.releaseControls() end)
    return true
end

local function boot()
    repeat task.wait() until game:IsLoaded()
    task.wait(1)

    buildUI()
    setupQoL()
    wireEvents()

    guardCharacter(LP.Character)
    track(LP.CharacterAdded:Connect(function(c)
        task.wait(0.5)
        guardCharacter(c)
    end))

    -- انتظر حتى يتم العثور على plot الخاص بك (سيتغير رقم slot بعد الانتقال إلى خادم آخر)
    local t0 = os.clock()
    while S.alive and not resolvePlot() and os.clock() - t0 < 45 do
        S.status = "انتظار العثور على القاعدة"
        updateUI()
        task.wait(1)
    end
    if not S.plot then
        warn("[Egg] หา plot ของตัวเองไม่เจอ - หยุดทำงาน")
        _G.EggStop()
        return
    end
    log("plot", S.plot.Name, "| pen", tostring(S.pen and S.pen.Position))

    B.claimOffline()

    -- نظّف العناصر المتبقية من الجلسة السابقة
    tendBase()

    -- جدّد نفسك بعد الانتقال إلى خادم آخر
    if CFG.SurviveTeleport and CFG.SourceUrl then
        pcall(function()
            queue_on_teleport(([[
                _G.EggConfig = game:GetService("HttpService"):JSONDecode(%q)
                loadstring(game:HttpGet(%q))()
            ]]):format(game:GetService("HttpService"):JSONEncode({
                Area = CFG.Area, ChainGrab = CFG.ChainGrab, KeepAbove = tostring(CFG.KeepAbove),
                MinEggRate = tostring(CFG.MinEggRate), AutoSell = CFG.AutoSell, AutoHatch = CFG.AutoHatch,
            }), CFG.SourceUrl))
        end)
    end

    -- حلقة UI
    spawnLoop(function()
        updateUI()
        task.wait(0.35)
    end)

    -- الحلقة الرئيسية
    spawnLoop(function()
        if S.paused then
            S.status = "متوقف مؤقتًا"
            task.wait(0.5)
            return
        end
        if isDead() then
            if not reviveIfDead() then
                S.status = "الشخصية ماتت - يلزم إعادة الدخول"
                task.wait(5)
            end
            return
        end
        if not U.char() then
            S.status = "انتظار ظهور الشخصية"
            task.wait(1)
            return
        end
        if not S.plot or not S.plot.Parent then
            resolvePlot()
            task.wait(1)
            return
        end
        cycle()
    end)

    log(("started | preset %s | mode %s | F2 pause  F3 mode  F4 hide")
        :format(tostring(CFG.Preset), tostring(CFG.MoveMode)))
    log("commands: _G.EggStart() _G.EggPause() _G.EggMode() _G.EggSet{} _G.EggRelease() _G.EggStop()")
end

task.spawn(boot)