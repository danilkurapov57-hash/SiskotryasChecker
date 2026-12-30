@echo off
chcp 65001 >nul
title Minecraft Clan Cheat Checker v2.6 (All-in-One)
set "CHECKER_FILE=%~f0"
set "CHECKER_DIR=%~dp0"
set "CHECKER_ARGS=%*"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$lines = [System.IO.File]::ReadAllLines($env:CHECKER_FILE, [System.Text.Encoding]::UTF8); $idx = [Array]::IndexOf($lines, '###POWERSHELL_START###'); $code = ($lines[($idx+1)..($lines.Length-1)] -join [Environment]::NewLine); $sb = [ScriptBlock]::Create($code); if ($env:CHECKER_ARGS -match '-Quick') { & $sb -Quick } else { & $sb }"
echo.
pause
exit /b
###POWERSHELL_START###
#Requires -Version 5.1
<#
.SYNOPSIS
    Minecraft Clan Cheat Checker v2.5 (Local Read-Only Scanner)
.DESCRIPTION
    Проверяет ПК на наличие 200+ популярных читов Minecraft (RU/СНГ и зарубежных),
    переименованных .jar модов, X-Ray ресурспаков (ZIP и папки), ярлыков (.lnk),
    конфигов за последние 14 дней, инжекторов, логов, Загрузок, Recent, Prefetch,
    Корзины и запущенных процессов.
.PARAMETER ExtraPaths
    Дополнительные пути к папкам Minecraft для проверки (опционально).
.PARAMETER Quick
    Быстрый режим (пропустить полное сканирование всех дисков C:, D:, E:...).
.PARAMETER NoReport
    Не сохранять текстовый отчёт в папку reports.
#>

param(
    [string[]]$ExtraPaths = @(),
    [switch]$Quick,
    [switch]$NoReport
)

$ErrorActionPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

Add-Type -AssemblyName System.IO.Compression.FileSystem

# ==============================================================================
#  БАЗА СИГНАТУР ЧИТОВ v2.5 (200+ СОФТОВ, ЛЕГКО ДОПОЛНЯТЬ!)
# ==============================================================================

# 1. Явные читы, клиенты, лаунчеры, чит-моды и инжекторы (CRITICAL)
$CriticalSignatures = @(
    # --- Лаунчеры читов и свежие/топовые RU & СНГ клиенты ---
    'exclusion', 'exclusionlauncher', 'exclusion launcher',
    'nursultan', 'нурсултан', 'nurik', 'нурик', '.nur',
    'celestial', 'calestial', 'селестиал', 'celka', 'целка', '.celka',
    'catlavan', 'катлаван', 'catlean',
    'expensive', 'экспенсив', 'expensive visual',
    'wexside', 'вексайд', '.wex',
    'akrien', 'акриен', '.akr',
    'deadcode', 'дедкод',
    'fluger', 'флюгер',
    'minced', 'минсед',
    'excellent', 'экселент',
    'haruka', 'харука',
    'deltaclient', 'delta client', 'deltaloader',
    'dimasik', 'dimasikclient', 'димасик',
    'rockstar', 'рокстар', 'rockstarclient',
    'richclient', 'rich-client', 'rich_client', 'richpremium',
    'wildclient', 'wild client',
    'arbuz', 'arbuzclient', 'арбуз',
    'avalora', 'авалора', 'avalone', 'avalonclient',
    'bebraware', 'бебравар',
    'boberware', 'бобервар',
    'venusware', 'венусвар', 'venusfree', 'venuswarefree', 'venusclient',
    'neverhook', 'неверхук', 'neverware', 'neverlose',
    'nightdlc', 'nightclient', 'nightware', 'nightx',
    'epfirium', 'эфириум',
    'wissend', 'виссенд',
    'zamorozka', 'keazclient', 'rynware', 'pivoclient', 'cabaletta', 'gishcode',
    'ponos', 'emortalityclient', 'dreampool', 'clowdylite', 'clowdy', 'rasty',
    'newcode', 'newlauncher', 'flauncher', 'wenose', 'monoton', 'vredux',
    'shineclient', 'darkside', 'britva', 'verist', 'evaware', 'dettex', 'relake',
    'bushroot', 'spookyclient', 'ezka', 'exire', 'extazyy', 'troxill', 'trohiil',
    'dauntiblyat', 'rename-me-please', 'renamemeplease', 'edit-me', 'takker',
    'xameleon', 'fuzeclient', 'fuze-client', 'fuze_client', 'hakari', 'rogalik',
    'sperma', 'luminex', 'babkalogs', 'topkaautobuy', 'gumballoffmode',
    'holyclient', 'zetavisuals', 'zeta visuals', 'phasma', 'фазма', 'appledlc', 'applebuy',

    # --- Популярные зарубежные / Anarchy / Crystal PvP / Ghost / Blatant клиенты ---
    '3arthh4ck', 'earthhack',
    'amethyst client', 'amethystclient', 'aristois', 'aristoriys', 'astolfo', 'ate48',
    'augustus', 'azura', 'azuraclient',
    'baritone', 'bariton', 'fabritone',
    'bleachhack', 'bleach-hack', 'bleach_hack', 'borion', 'bozar', 'boze', 'buze',
    'cobolt', 'core client', 'coreclient', 'creepysalhack', 'darkclient',
    'doomsday', 'doomsdayclient', 'dreamclient',
    'driplite', 'drip-lite', 'drip_lite', 'drip lite',
    'entropyclient', 'eternityclient', 'exhibition',
    'faurax', 'fdpclient', 'forgehax', 'forge-hax', 'forge_hax', 'fusion+',
    'futureclient', 'gamesense', 'ghostclient', 'ghost-client', 'ghost_client',
    'grim client', 'grimclient', 'horion', 'huzuni',
    'impactclient', 'itami', 'jigsaw', 'juul',
    'kamiblue', 'kami-blue', 'kami_blue', 'kami blue', 'kinodupe', 'koid', 'konas', 'kronos',
    'larp client', 'larpclient', 'liquidbounce', 'liquid-bounce', 'liquid_bounce',
    'matix', 'meteorclient', 'meteor-client', 'meteordevelopment', 'метиор',
    'mioclient', 'moonhack', 'moon-hack', 'moon_hack',
    'nitro orchard', 'nitroorchard', 'nodus', 'norules', 'no-rules', 'no_rules',
    'novaclient', 'nova-dev', 'novoline', 'nullpoint', 'osiris', 'oyvey',
    'packet client', 'packetclient', 'phobos', 'prestigeclient', 'pyroclient',
    'ravenb+', 'ravenb++', 'ravenb3', 'ravenb4', 'ravenbs', 'ravenxd',
    'riseclient', 'rootnet', 'rusherhack', 'rusher-hack', 'rusher_hack',
    'salhack', 'seppuku', 'shoreline', 'sigma5', 'skillclient', 'skill-client', 'skill_client',
    'skidclient', 'slinky', 'starhack', 'tenacity',
    'thunderhack', 'thunder-hack', 'thunder_hack', 'тандерхак',
    'trouserstreak', 'meteorrejects',
    'vapev4', 'vapelite', 'vape_v4', 'vape_lite', 'vape v4', 'vape lite',
    'vestige', 'hanabi', 'myau', 'opalclient', 'breezeclient', 'crosssine',
    'weepcraft', 'westclient', 'whiteout', 'winnerclient', 'wolfram',
    'wurst', 'wurstclient', 'wurst+2', 'wurst+3', 'xatz', 'zeroday',
    'zues', 'zeusclient', 'zeus-client', 'zeus_client', 'abyssclient',

    # --- Чит-моды, X-Ray, автоматизация и запрещённые PvP-моды ---
    'xray', 'x-ray', 'x_ray', 'рентген', 'advanced xray', 'advenced x-ray', 'xray ultimate',
    'seedcracker', 'seed-cracker', 'seed_cracker',
    'diamondsim', 'diamond-sim', 'diamond_sim',
    'autototem', 'killaura', 'triggerbot', 'autoclicker', 'autoclicky', 'opautoclicker', 'gsautoclicker',
    'autoattack', 'autofish', 'spambot',
    'autocrystal', 'crystalaura', 'marlowcrystal', 'cwcrystal', 'crystaloptimizer',
    'hitbox', 'hitboxes', 'aimbot', 'aimassist', 'aim assistance',
    'wallhack', 'chestesp', 'playeresp', 'storageesp', 'entityesp',
    'cavefinder', 'orefinder', 'oresim', 'basefinder', 'stashfinder',
    'antiknockback', 'scaffold', 'pingspoof', 'fakelag', 'backtrack',
    'anchormacro', 'autoanchor', 'automace', 'maceswap',
    'elytraswap', 'armorhotswap', 'chestswap', 'autoarmor', 'lowdurabilityswitcher',
    'invmove', 'inv-move', 'inv_move', 'inventory walk', 'inventorywalk',
    'speedwalk', 'speedfly', 'cheat mode', 'cheatmode',
    'goprone', 'element3d', 'shieldbreaker', 'fastplace', 'fastbreak',
    'boatfly', 'elytrafly', 'selfdestruct', 'wtap', 'autopot', 'autosoup',
    'autoweb', 'autotrap', 'holefiller',
    'cleancut', 'clean-cut', 'clean_cut', 'swingthroughgrass', 'swing-through-grass', 'swing_through_grass',
    'smartmoving', 'smart-moving', 'smart_moving',
    'savesearcher', 'save-searcher', 'save_searcher',
    'worlddownloader', 'world-downloader', 'world_downloader',
    'tradefinder', 'trade-finder', 'trade_finder',
    'chorusfind', 'chorus-find', 'chorus_find',
    'chunkcopy', 'chunk-copy', 'chunk_copy',
    'stepup', 'step-up', 'step_up',
    'clientcommands', 'client-commands', 'client_commands',
    'camerautils', 'camera-utils', 'camera_utils',
    'cheatutils', 'cheat-utils', 'cheat_utils',
    'universalmod', 'universal-mod', 'universal_mod',

    # --- Инжекторы, редакторы памяти, ограничители сети и чистильщики следов ---
    'cheatengine', 'cheat-engine', 'cheat_engine',
    'processhacker', 'systeminformer',
    'extremeinjector', 'xenos', 'ghinjector', 'dllinjector',
    'jbytemod', 'jbyteedit',
    'usnjournal', 'prefetchcleaner', 'shellbagcleaner', 'shellbag', 'skidcleaner',
    'wisefolder', 'wise-folder', 'wise_folder',
    'netlimiter', 'net-limiter', 'net_limiter'
)

# 2. Короткие и контекстные названия клиентов/модов (проверяются по границам слов!)
#    Все из вашего списка (Abyss, Aegis, Akira, Alien, Delta, Vape, Drip, Meteor, Impact и т.д.)
$ContextSuspiciousSignatures = @(
    # Клиенты с короткими/обычными именами из списка 1-171 и regex
    'abyss', 'aegis', 'akira', 'alien', 'amethyst', 'anubis', 'aoba', 'apollon',
    'ares', 'atomic', 'aurora', 'аврора', 'autumn', 'blackout', 'bloody', 'cheeto',
    'coffee', 'cortex', 'delta', 'дельта', 'destroy', 'divine', 'drip', 'entropy',
    'envy', 'eternity', 'falcon', 'flare', 'flux', 'future', 'grim', 'holy', 'hydra',
    'icarus', 'impact', 'inertia', 'jex', 'kami', 'kilo', 'kura', 'lambda', 'lime',
    'lumina', 'melon', 'meteor', 'metro', 'mio', 'monka', 'moon', 'night', 'pandora',
    'payload', 'postman', 'prestige', 'argon', 'raven', 'reflex', 'remix', 'rich', 'рич',
    'rise', 'serenity', 'sigma', 'skilled', 'squad', 'сквад', 'vape', 'vector',
    'venus', 'vision', 'wild', 'вайлд', 'winter', 'wwe', 'zephyr', 'zeta',
    'r3d', 'jessica', 'lumberjack', 'infinity', 'winner', 'nova', 'ricardo',
    'faker', 'eclipse', 'hush', 'hach', 'vortex', 'astra', 'nuclear', 'feather',
    'gumball', 'ncode', 'систем', 'лаурчер',

    # Моды / утилиты / конфиги из списка (часто запрещены в кланах/на серверах)
    'freecam', 'tweakeroo', 'litematica', 'schematica', 'inventoryprofilesnext',
    'viabackwards', 'viaforge', 'viaproxy', 'reach', 'velocity', 'esp', 'tracers',
    'blink', 'timerhack', 'flyhack', 'speedhack', 'nofall', 'trigger', 'optimizer',
    'hotbar', 'clicker', 'macro', 'injector', 'inject', 'bypass', 'cheat', 'чит',
    'hack', 'hax', 'fullbright', 'recaf', 'dnspy', 'bytecodeviewer'
)

# Более узкий список контекстных слов для папок ВНЕ Minecraft (Desktop/Downloads/Documents/Temp),
# чтобы не срабатывать на обычные программы Windows, но ловить все чит-архивы и exe
$ExternalContextSignatures = @(
    'abyss', 'aegis', 'akira', 'anubis', 'aoba', 'apollon', 'ares', 'atomic',
    'aurora', 'аврора', 'blackout', 'bloody', 'cheeto', 'cortex', 'delta', 'дельта',
    'drip', 'entropy', 'envy', 'eternity', 'falcon', 'flare', 'flux', 'future',
    'grim', 'hydra', 'icarus', 'impact', 'inertia', 'jex', 'kami', 'kilo', 'kura',
    'lambda', 'lumina', 'melon', 'meteor', 'mio', 'monka', 'moon', 'pandora',
    'prestige', 'argon', 'raven', 'reflex', 'remix', 'rich', 'рич', 'rise',
    'serenity', 'sigma', 'squad', 'сквад', 'vape', 'venus', 'wild', 'вайлд',
    'winter', 'zephyr', 'zeta', 'ricardo', 'vortex', 'astra', 'nuclear', 'feather', 'ncode',
    'freecam', 'tweakeroo', 'litematica', 'inventoryprofilesnext', 'viabackwards',
    'viaforge', 'viaproxy', 'clicker', 'injector', 'bypass', 'cheat', 'чит',
    'hack', 'hax', 'recaf', 'dnspy', 'bytecodeviewer', 'лаурчер'
)

# 3. Сигнатуры внутри .jar файлов (классы, пакеты, mod id / entrypoints)
$JarInternalCritical = @(
    'meteordevelopment', 'wurstclient', 'baritone', 'fabritone', 'thunderhack',
    'liquidbounce', 'doomsday', 'nursultan', 'celestial', 'calestial', 'expensive',
    'wexside', 'akrien', 'deadcode', 'catlavan', 'evaware', 'minced', 'rockstar',
    'verist', 'dettex', 'monoton', 'excellent', 'relake', 'dimasik', 'prestige',
    'argon', 'slinky', 'fluger', 'haruka', 'wissend', 'zamorozka', 'bebraware',
    'boberware', 'venusware', 'neverhook', 'avalora', 'arbuz', 'exclusionlauncher', 'exclusionclient',
    'killaura', 'autototem', 'triggerbot', 'autocrystal', 'crystalaura', 'aimassist',
    'aimbot', 'hitbox', 'hitboxes', 'chestesp', 'storageesp', 'playeresp',
    'wallhack', 'xray', 'x_ray', 'seedcracker', 'oresim', 'cavefinder', 'diamondsim',
    'anchormacro', 'autoanchor', 'automace', 'shieldbreaker', 'pingspoof',
    'fakelag', 'backtrack', 'selfdestruct', 'boze', 'shoreline', 'rusherhack',
    'bleachhack', 'futureclient', 'kamiblue', 'phobos', 'konas', 'salhack',
    '3arthh4ck', 'earthhack', 'fdpclient', 'ravenb', 'ravenxd', 'novoline',
    'tenacity', 'augustus', 'astolfo', 'vape', 'driplite', 'trouserstreak',
    'marlowcrystal', 'crystaloptimizer', 'forgehax', 'seppuku', 'aristois',
    'huzuni', 'nodus', 'jigsaw', 'wolfram', 'weepcraft', 'xatz', 'zeroday',
    'topkaautobuy', 'babkalogs', 'newcode', 'vredux', 'luminex', 'invmove',
    'lowdurabilityswitcher', 'swingthroughgrass', 'worlddownloader', 'cheatutils'
)

$JarInternalSuspicious = @(
    'freecam', 'tweakeroo', 'litematica', 'scaffold', 'elytraswap', 'armorhotswap',
    'chestswap', 'maceswap', 'fastplace', 'autoarmor', 'goprone', 'autofish',
    'viabackwards', 'viaforge', 'viaproxy', 'inventoryprofilesnext', 'savesearcher',
    'tradefinder', 'chorusfind', 'chunkcopy', 'camerautils', 'clientcommands',
    'combat/killaura', 'modules/combat', 'module/combat', 'cheat/', 'hack/',
    'hax/', 'bypass/', 'injector/'
)

# 4. Белый список популярных легитимных модов/библиотек (снижает ложные срабатывания)
$LegitWhitelist = @(
    'fabric-api', 'fabric-loader', 'fabric-language-kotlin', 'forge-', 'neoforge',
    'optifine', 'sodium', 'lithium', 'phosphor', 'starlight', 'iris', 'indium',
    'ferritecore', 'entityculling', 'immediatelyfast', 'modernfix', 'memoryleakfix',
    'reeses-sodium-options', 'reeses_sodium_options', 'sodium-extra', 'sodiumextra',
    'modmenu', 'cloth-config', 'architectury', 'geckolib', 'nightconfig', 'night-config',
    'malilib', 'moonlight', 'fluxnetworks', 'discord-rich-presence', 'simple-discord-rpc',
    'plasmovoice', 'voicechat', 'simple-voice-chat', 'replaymod', 'appleskin',
    'jei-', 'roughlyenoughitems', 'emi-', 'xaeros', 'journeymap', 'jade-', 'wthit',
    'laby', 'lunar', 'badlion', 'essentials', 'essential_',
    'continuity', 'lambdynamiclights', 'zoomify', 'ok-zoomer', 'okzoomer',
    'logical_zoom', 'wi-zoom', 'skinlayers', '3dskinlayers', 'emf_', 'etf_',
    'entity_model_features', 'entity_texture_features', 'citresewn', 'animatica',
    'capes', 'betterf3', 'fpsreducer', 'dynamic-fps', 'dynamicfps', 'krypton',
    'lazydfu', 'smoothboot', 'noisium', 'c2me', 'spark-', 'balm-', 'bookshelf',
    'curios', 'patchouli', 'placebo', 'puzzleslib', 'yungsapi', 'kotlinforforge',
    'mixinextras', 'spongepowered', 'ow2', 'asm-', 'gson', 'guava', 'netty',
    'lwjgl', 'log4j', 'slf4j', 'commons-', 'jackson-', 'jna-', 'oshi-', 'icu4j',
    'authlib', 'brigadier', 'datafixerupper', 'text2speech', 'javabridge', 'patchy',
    'wilderwild', 'biomesoplenty', 'twilightforest', 'create-', 'flywheel', 'botania',
    'mekanism', 'thermal', 'appliedenergistics', 'ae2-', 'refinedstorage',
    'immersiveengineering', 'tconstruct', 'mantle', 'chisel', 'quark', 'supplementaries',
    'farmersdelight', 'alexsmobs', 'iceandfire', 'cobblemon', 'pixelmon', 'sereneseasons',
    'fallingleaves', 'visuality', 'sound-physics', 'presencefootsteps', 'chat_heads',
    'chatheads', 'shulkerboxtooltip', 'tooltipfix', 'mousetweaks', 'controlling',
    'searchables', 'modelfix', 'debugify', 'moreculling', 'exordium',
    'enhancedblockentities', 'nvidium', 'vulkanmod', 'distanthorizons', 'bobby', 'voxy',
    'placeholder-api', 'polymer', 'cardinal-components', 'trinkets', 'pehkui',
    'origins', 'apoli', 'calio', 'midnightlib', 'yet_another_config_lib', 'yacl',
    'fzzy_config', 'owo-lib', 'accessories', 'glitchcore', 'terrablender', 'citadel',
    'resourcefullib', 'resourcefulconfig', 'athena', 'chipped', 'handcrafted',
    'ad_astra', 'botarium', 'moon_phase', 'fullbright-ub',
    'microsoft', 'windows', 'nvidia', 'amd', 'intel', 'steam', 'discord', 'telegram',
    'chrome', 'firefox', 'edge', 'opera', 'yandex', 'spotify', 'obs', 'vscode',
    'visual studio', 'jetbrains', 'python', 'nodejs', 'git', '7-zip', 'winrar',
    'bloody7', 'bloody6' # драйверы мышек Bloody (если хотите проверять и их — удалите эту строку)
)

# 5. Ключевые слова для X-Ray и чит-ресурспаков
$ResourcePackCritical = @(
    'xray', 'x-ray', 'x_ray', 'рентген', 'wallhack', 'orefinder', 'cavefinder', 'chestesp',
    'ancientdebris', 'debris_xray', 'netherite_xray', 'diamond_xray', 'invisible_blocks',
    'transparent_stone', 'see_through', 'cheatpack', 'hackpack', 'xray ultimate'
)

$ResourcePackSuspicious = @(
    'transparent', 'invisible', 'esp', 'hitbox', 'outline', 'ore', 'ores',
    'glowing_ore', 'glow_ore', 'debris', 'netherite', 'fullbright', 'nofog',
    'no-fog', 'no_fog', 'anti-fog', 'antifog', 'bright', 'cheat', 'чит', 'hack', 'wall'
)

# Базовые блоки, которые делают невидимыми в X-Ray ресурспаках
$XrayTerrainBlocks = @(
    'stone.json', 'deepslate.json', 'netherrack.json', 'dirt.json', 'grass_block.json',
    'andesite.json', 'diorite.json', 'granite.json', 'tuff.json', 'gravel.json',
    'sand.json', 'sandstone.json', 'basalt.json', 'blackstone.json', 'end_stone.json',
    'soul_sand.json', 'soul_soil.json', 'calcite.json', 'cobblestone.json'
)

# Известные корневые папки читов (в C:\, D:\, %APPDATA%, %LOCALAPPDATA%, %USERPROFILE%)
$KnownCheatRootFolders = @(
    'celestial', '.celestial', 'calestial', 'celka', '.celka',
    'nursultan', '.nursultan', 'nurik', '.nur',
    'expensive', '.expensive', 'wexside', '.wexside', '.wex',
    'akrien', '.akrien', '.akr', 'deadcode', '.deadcode',
    'richclient', 'wildclient', 'excellent', '.excellent',
    'catlavan', '.catlavan', 'deltaclient', 'delta',
    'haruka', 'rockstar', 'minced', '.minced', 'evaware', '.evaware',
    'verist', 'dettex', 'monoton', 'relake', 'dimasik', 'fluger', '.fluger',
    'exclusion', '.exclusion', 'exclusionlauncher', 'avalora', 'avalone',
    'bebraware', 'boberware', 'venusware', 'neverhook', 'zamorozka',
    'arbuz', 'arbuzclient', 'wissend', 'newcode', 'vredux', 'britva',
    'doomsday', 'vape', 'vapev4', 'vapelite', 'drip', 'driplite',
    'slinky', 'augustus', 'novoline', 'tenacity', 'liquidbounce',
    'meteor-client', 'wurst', 'aristois', 'rusherhack', 'future', 'thunderhack',
    'boze', 'shoreline', 'mio', 'prestige', 'argon', 'fdpclient', 'sigma5',
    'baritone', 'matix', 'impact', 'inertia', 'bleachhack', 'phobos', 'konas', 'salhack'
)

# Регулярка для конфигов за последние 14 дней (аналог Everything dm:last14days)
$RecentConfigRegex = '(^|[^a-zа-яё0-9])(shellbag|bariton|baritone|freecam|tweakeroo|litematica|hotbar|gumball|crystaloptimizer|autocrystal|viabackwards|viaforge|viaproxy|hitbox|hitboxes|elytraswap|armorhotswap|x[-_]?ray|clean[-_]?cut|smart[-_]?moving|save[-_]?searcher|world[-_]?downloader|trade[-_]?finder|chorus[-_]?find|inv[-_]?move|chunk[-_]?copy|seed[-_]?cracker|diamond[-_]?sim|forge[-_]?hax|step[-_]?up|client[-_]?commands|camera[-_]?utils|cheat[-_]?utils|universal[-_]?mod|swing[-_]?through[-_]?grass|lowdurabilityswitcher|inventoryprofilesnext|nursultan|celestial|catlavan|expensive|wexside|akrien|deadcode|fluger|minced|haruka|exclusion|meteor|wurst|doomsday|vape|drip|boze|thunderhack|liquidbounce|killaura|autototem|triggerbot|reach)([^a-zа-яё0-9]|$)'

# ==============================================================================
#  ХРАНИЛИЩЕ РЕЗУЛЬТАТОВ И ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ
# ==============================================================================

$ScriptFile = if ($env:CHECKER_FILE) { $env:CHECKER_FILE } else { $MyInvocation.MyCommand.Path }
$ScriptDir = if ($env:CHECKER_DIR) { $env:CHECKER_DIR.TrimEnd('\') } elseif ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$ReportsOwnDir = Join-Path $ScriptDir 'checker_reports'
$StartTime = Get-Date
$Findings = New-Object System.Collections.Generic.List[PSObject]
$SeenFindings = New-Object System.Collections.Generic.HashSet[string]
$WshShell = $null
try { $WshShell = New-Object -ComObject WScript.Shell } catch {}

$Stats = @{
    FilesScanned = 0
    JarsInspected = 0
    ResourcePacksInspected = 0
    McDirsFound = 0
}

function Write-Banner {
    Clear-Host
    Write-Host "========================================================================" -ForegroundColor Cyan
    Write-Host "   MINECRAFT CLAN CHEAT CHECKER  |  v2.6  |  200+ Signatures + Full PC" -ForegroundColor White
    Write-Host "========================================================================" -ForegroundColor Cyan
    Write-Host ("  Дата/время  : {0}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss")) -ForegroundColor Gray
    Write-Host ("  Пользователь: {0}  |  ПК: {1}" -f $env:USERNAME, $env:COMPUTERNAME) -ForegroundColor Gray
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    $adminText = if ($isAdmin) { "ДА (полный доступ к Prefetch и процессам)" } else { "НЕТ (запустите от имени админа для проверки Prefetch)" }
    Write-Host ("  Права адм.  : {0}" -f $adminText) -ForegroundColor $(if ($isAdmin) { "Green" } else { "Yellow" })
    Write-Host "========================================================================" -ForegroundColor Cyan
    Write-Host ""
}

function Write-Section {
    param([string]$Title)
    Write-Host ""
    Write-Host ("--- [ {0} ] ---" -f $Title) -ForegroundColor Cyan
}

function Add-Finding {
    param(
        [ValidateSet('CRITICAL', 'SUSPICIOUS', 'INFO')]
        [string]$Severity,
        [string]$Category,
        [string]$Reason,
        [string]$TargetPath,
        [string]$Details = ""
    )

    $key = "$Severity|$Category|$TargetPath|$Reason"
    if (-not $SeenFindings.Add($key)) { return }

    $item = [PSCustomObject]@{
        Severity = $Severity
        Category = $Category
        Reason   = $Reason
        Path     = $TargetPath
        Details  = $Details
    }
    $Findings.Add($item)
}

function Test-IsWhitelisted {
    param([string]$Name)
    $lower = $Name.ToLowerInvariant()
    foreach ($w in $LegitWhitelist) {
        if ($lower.Contains($w)) { return $true }
    }
    return $false
}

# Предкомпилированные регулярные выражения (ускоряют сканирование в 3-4 раза)
$script:ContextRegex = [regex]::new(
    '(^|[^a-zа-яё0-9])(' + (($ContextSuspiciousSignatures | ForEach-Object { [regex]::Escape($_) }) -join '|') + ')([^a-zа-яё0-9]|$)',
    [System.Text.RegularExpressions.RegexOptions]::Compiled
)
$script:ExternalContextRegex = [regex]::new(
    '(^|[^a-zа-яё0-9])(' + (($ExternalContextSignatures | ForEach-Object { [regex]::Escape($_) }) -join '|') + ')([^a-zа-яё0-9]|$)',
    [System.Text.RegularExpressions.RegexOptions]::Compiled
)

function Test-NameAgainstCheats {
    param(
        [string]$Name,
        [bool]$StrictContext = $false
    )

    if ([string]::IsNullOrWhiteSpace($Name)) { return $null }
    $lower = $Name.ToLowerInvariant()

    # 1. Однозначные CRITICAL сигнатуры (точное вхождение)
    foreach ($sig in $CriticalSignatures) {
        if ($lower.Contains($sig)) {
            return [PSCustomObject]@{ Severity = 'CRITICAL'; Match = $sig }
        }
    }

    # 2. Если файл/папка в белом списке легитимных — не триггерим контекстные слова
    if (Test-IsWhitelisted -Name $lower) { return $null }

    # 3. Контекстные сигнатуры: один быстрый скомпилированный regex с границами слов
    $rx = if ($StrictContext) { $script:ContextRegex } else { $script:ExternalContextRegex }
    $m = $rx.Match($lower)
    if ($m.Success) {
        return [PSCustomObject]@{ Severity = 'SUSPICIOUS'; Match = $m.Groups[2].Value }
    }

    return $null
}

function Test-IsInOwnDirectory {
    param([string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { return $false }
    if ($ScriptFile -and $Path.Equals($ScriptFile, [System.StringComparison]::OrdinalIgnoreCase)) { return $true }
    if ($ReportsOwnDir -and $Path.StartsWith($ReportsOwnDir, [System.StringComparison]::OrdinalIgnoreCase)) { return $true }
    return $false
}

function Resolve-LnkTarget {
    param([string]$LnkPath)
    if ($null -eq $WshShell) { return $null }
    try {
        $sc = $WshShell.CreateShortcut($LnkPath)
        return $sc.TargetPath
    } catch {
        return $null
    }
}

# ==============================================================================
#  ГЛУБОКАЯ ПРОВЕРКА .JAR МОДОВ (ВЫЯВЛЯЕТ ПЕРЕИМЕНОВАННЫЕ ЧИТЫ)
# ==============================================================================

function Inspect-JarFile {
    param(
        [string]$JarPath,
        [string]$Category = "MOD-JAR"
    )

    $Stats.JarsInspected++
    $fileName = [System.IO.Path]::GetFileName($JarPath)
    $fileLower = $fileName.ToLowerInvariant()
    $zip = $null

    try {
        $zip = [System.IO.Compression.ZipFile]::OpenRead($JarPath)
        $entries = $zip.Entries

        $modId = ""
        $modName = ""
        $criticalHits = New-Object System.Collections.Generic.HashSet[string]
        $suspiciousHits = New-Object System.Collections.Generic.HashSet[string]

        # 1. Читаем метаданные мода (без description, чтобы избежать ложных срабатываний)
        $metaFiles = @('fabric.mod.json', 'META-INF/mods.toml', 'META-INF/neoforge.mods.toml', 'mcmod.info', 'quilt.mod.json', 'META-INF/MANIFEST.MF')
        foreach ($mf in $metaFiles) {
            $entry = $zip.GetEntry($mf)
            if ($null -ne $entry -and $entry.Length -lt 524288) {
                $reader = New-Object System.IO.StreamReader($entry.Open(), [System.Text.Encoding]::UTF8)
                $content = $reader.ReadToEnd()
                $reader.Dispose()

                $metaCheckText = ""

                if ($mf -eq 'fabric.mod.json' -or $mf -eq 'quilt.mod.json') {
                    try {
                        $j = $content | ConvertFrom-Json
                        if ($j.id) { $modId = [string]$j.id }
                        if ($j.name) { $modName = [string]$j.name }
                        $epJson = if ($j.entrypoints) { ($j.entrypoints | ConvertTo-Json -Compress -Depth 4) } else { "" }
                        $authJson = if ($j.authors) { ($j.authors | ConvertTo-Json -Compress -Depth 3) } else { "" }
                        $mixJson = if ($j.mixins) { ($j.mixins | ConvertTo-Json -Compress -Depth 3) } else { "" }
                        $metaCheckText = "$modId $modName $epJson $authJson $mixJson"
                    } catch {
                        if ($content -match '"id"\s*:\s*"([^"]+)"') { $modId = $Matches[1] }
                        if ($content -match '"name"\s*:\s*"([^"]+)"') { $modName = $Matches[1] }
                        $metaCheckText = "$modId $modName"
                    }
                } elseif ($mf -match 'mods\.toml') {
                    if ($content -match 'modId\s*=\s*"([^"]+)"') { $modId = $Matches[1] }
                    if ($content -match 'displayName\s*=\s*"([^"]+)"') { $modName = $Matches[1] }
                    $metaCheckText = "$modId $modName"
                } elseif ($mf -eq 'mcmod.info') {
                    if ($content -match '"modid"\s*:\s*"([^"]+)"') { $modId = $Matches[1] }
                    if ($content -match '"name"\s*:\s*"([^"]+)"') { $modName = $Matches[1] }
                    $metaCheckText = "$modId $modName"
                } elseif ($mf -eq 'META-INF/MANIFEST.MF') {
                    $metaCheckText = $content
                }

                $metaLower = $metaCheckText.ToLowerInvariant()
                if ($metaLower) {
                    foreach ($sig in $JarInternalCritical) {
                        if ($metaLower.Contains($sig)) {
                            [void]$criticalHits.Add("meta:$sig")
                        }
                    }
                    foreach ($sig in $JarInternalSuspicious) {
                        if ($metaLower.Contains($sig)) {
                            [void]$suspiciousHits.Add("meta:$sig")
                        }
                    }
                }
            }
        }

        # 2. Сканируем пути классов и пакетов внутри JAR
        $entryCount = 0
        $isKnownIris = ($modId -eq 'iris' -or $fileLower.StartsWith('iris-'))
        foreach ($e in $entries) {
            $entryCount++
            $p = $e.FullName.ToLowerInvariant()

            if ($p.EndsWith('.class') -or $p.Contains('mixin') -or $p.EndsWith('.dll') -or $p.EndsWith('.so') -or $p.EndsWith('.exe')) {
                if ($p.EndsWith('.dll') -or $p.EndsWith('.exe')) {
                    if (-not (Test-IsWhitelisted -Name $fileLower) -and -not ($p -match 'lwjgl|jinput|openal|opus|rnnoise|voicechat|plasmo|jna|sqlite')) {
                        [void]$suspiciousHits.Add("embedded-binary:$($e.Name)")
                    }
                }

                foreach ($sig in $JarInternalCritical) {
                    if ($p.Contains($sig)) {
                        if ($sig -eq 'celestial' -and ($isKnownIris -or $p -match 'celestialuniform|celestialbody|celestialangle|irisshaders')) {
                            continue
                        }
                        [void]$criticalHits.Add("class:$sig")
                    }
                }
                foreach ($sig in $JarInternalSuspicious) {
                    if ($p.Contains($sig)) {
                        [void]$suspiciousHits.Add("class:$sig")
                    }
                }
            }
        }

        # 3. Проверка на маскировку (подмена имени файла под известный легитимный мод)
        $disguiseNames = @('sodium', 'optifine', 'iris', 'lithium', 'ferritecore', 'modmenu', 'voicechat', 'plasmovoice', 'appleskin', 'fabric-api', 'entityculling', 'replaymod')
        foreach ($legit in $disguiseNames) {
            if ($fileLower.Contains($legit) -and -not [string]::IsNullOrWhiteSpace($modId)) {
                $modIdNorm = ($modId.ToLowerInvariant() -replace '[-_\s]', '')
                $modNameNorm = ($modName.ToLowerInvariant() -replace '[-_\s]', '')
                $legitCore = ($legit -replace '[-_\s]', '')
                if (-not ($modIdNorm.Contains($legitCore) -or $modNameNorm.Contains($legitCore) -or $modIdNorm -match 'simplevoicechat|pvaddon|plasmo|reeses|sodiumextra|oculus')) {
                    Add-Finding -Severity 'CRITICAL' -Category $Category `
                        -Reason "ПЕРЕИМЕНОВАННЫЙ МОД! Файл похож на '$legit', но внутри ModID='$modId' ($modName)" `
                        -TargetPath $JarPath `
                        -Details "Возможная маскировка чита под популярный легитимный мод"
                }
            }
        }

        # 4. Выводим найденные сигнатуры внутри JAR
        if ($criticalHits.Count -gt 0) {
            $hitsList = ($criticalHits | Select-Object -First 8) -join ', '
            $metaInfo = if ($modId -or $modName) { "ModID='$modId', Name='$modName'" } else { "Без стандартных метаданных" }
            Add-Finding -Severity 'CRITICAL' -Category $Category `
                -Reason "Внутри JAR найдены чит-классы/сигнатуры ($hitsList)" `
                -TargetPath $JarPath `
                -Details "$metaInfo | Файлов в архиве: $entryCount"
        } elseif ($suspiciousHits.Count -gt 0) {
            if (-not (Test-IsWhitelisted -Name $fileLower) -and -not (Test-IsWhitelisted -Name $modId)) {
                $hitsList = ($suspiciousHits | Select-Object -First 8) -join ', '
                $metaInfo = if ($modId -or $modName) { "ModID='$modId', Name='$modName'" } else { "Без метаданных" }
                Add-Finding -Severity 'SUSPICIOUS' -Category $Category `
                    -Reason "Подозрительное содержимое JAR ($hitsList)" `
                    -TargetPath $JarPath `
                    -Details $metaInfo
            }
        }
    } catch {
        Add-Finding -Severity 'SUSPICIOUS' -Category $Category `
            -Reason "Не удалось прочитать JAR-архив (повреждён, заблокирован или нестандартный ZIP)" `
            -TargetPath $JarPath `
            -Details $_.Exception.Message
    } finally {
        if ($null -ne $zip) { $zip.Dispose() }
    }
}

# ==============================================================================
#  ГЛУБОКАЯ ПРОВЕРКА РЕСУРСПАКОВ (ZIP И РАСПАКОВАННЫЕ ПАПКИ)
# ==============================================================================

function Test-IsXrayBlockModelJson {
    param([string]$JsonText)
    if ([string]::IsNullOrWhiteSpace($JsonText)) { return $false }
    $t = $JsonText.ToLowerInvariant()
    if ($t -match '"parent"\s*:\s*"[^"]*(xray|invisible|empty|air|nothing|transparent)[^"]*"') { return $true }
    if ($t -match '"elements"\s*:\s*\[\s*\]') { return $true }
    if (-not ($t -match '"parent"') -and -not ($t -match '"faces"')) { return $true }
    return $false
}

function Inspect-ResourcePack {
    param([System.IO.FileSystemInfo]$PackItem)

    $Stats.ResourcePacksInspected++
    $nameLower = $PackItem.Name.ToLowerInvariant()
    $path = $PackItem.FullName

    # 1. Проверка имени ресурспака
    $nameFlagged = $false
    foreach ($sig in $ResourcePackCritical) {
        if ($nameLower.Contains($sig)) {
            Add-Finding -Severity 'CRITICAL' -Category 'RESOURCEPACK' `
                -Reason "Название ресурспака указывает на X-Ray / чит (совпадение: '$sig')" `
                -TargetPath $path
            $nameFlagged = $true
            break
        }
    }
    if (-not $nameFlagged) {
        foreach ($sig in $ResourcePackSuspicious) {
            $pattern = "(^|[^a-zа-яё0-9])" + [regex]::Escape($sig) + "([^a-zа-яё0-9]|$)"
            if ($nameLower -match $pattern) {
                Add-Finding -Severity 'SUSPICIOUS' -Category 'RESOURCEPACK' `
                    -Reason "Подозрительное название ресурспака (совпадение: '$sig')" `
                    -TargetPath $path
                break
            }
        }
    }

    # 2. Глубокая проверка содержимого (ZIP или папка)
    $mcmetaText = ""
    $xrayInvisibleBlocks = New-Object System.Collections.Generic.HashSet[string]
    $coreShadersFound = New-Object System.Collections.Generic.List[string]
    $xrayInternalHits = New-Object System.Collections.Generic.HashSet[string]

    if (-not $PackItem.PSIsContainer -and $nameLower.EndsWith('.zip')) {
        $zip = $null
        try {
            $zip = [System.IO.Compression.ZipFile]::OpenRead($path)
            foreach ($e in $zip.Entries) {
                $ep = $e.FullName.ToLowerInvariant().Replace('\', '/')

                if ($ep -eq 'pack.mcmeta' -or $ep.EndsWith('/pack.mcmeta')) {
                    if ($e.Length -lt 65536) {
                        $r = New-Object System.IO.StreamReader($e.Open(), [System.Text.Encoding]::UTF8)
                        $mcmetaText += "`n" + $r.ReadToEnd()
                        $r.Dispose()
                    }
                }

                if ($ep -match 'assets/minecraft/models/block/([^/]+\.json)$') {
                    $bFile = $Matches[1]
                    if ($bFile -in $XrayTerrainBlocks -and $e.Length -lt 16384) {
                        $mr = New-Object System.IO.StreamReader($e.Open(), [System.Text.Encoding]::UTF8)
                        $mJson = $mr.ReadToEnd()
                        $mr.Dispose()
                        if (Test-IsXrayBlockModelJson -JsonText $mJson) {
                            [void]$xrayInvisibleBlocks.Add($bFile)
                        }
                    }
                }

                if ($ep -match 'assets/minecraft/shaders/core/(.+)$') {
                    $coreShadersFound.Add($Matches[1])
                }

                if ($ep -match 'xray|x-ray|x_ray|wallhack|cavefinder|orefinder|invisible_block') {
                    [void]$xrayInternalHits.Add($e.FullName)
                }
            }
        } catch {
            # Пропускаем битые zip
        } finally {
            if ($null -ne $zip) { $zip.Dispose() }
        }
    } elseif ($PackItem.PSIsContainer) {
        $mcmetaPath = Join-Path $path 'pack.mcmeta'
        if (Test-Path -LiteralPath $mcmetaPath) {
            $mcmetaText = Get-Content -LiteralPath $mcmetaPath -Raw -Encoding UTF8
        }

        $modelsDir = Join-Path $path 'assets\minecraft\models\block'
        if (Test-Path -LiteralPath $modelsDir) {
            Get-ChildItem -LiteralPath $modelsDir -File | ForEach-Object {
                $bf = $_.Name.ToLowerInvariant()
                if ($bf -in $XrayTerrainBlocks -and $_.Length -lt 16384) {
                    $mJson = Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8
                    if (Test-IsXrayBlockModelJson -JsonText $mJson) {
                        [void]$xrayInvisibleBlocks.Add($bf)
                    }
                }
            }
        }

        $shadersDir = Join-Path $path 'assets\minecraft\shaders\core'
        if (Test-Path -LiteralPath $shadersDir) {
            Get-ChildItem -LiteralPath $shadersDir -File -Recurse | ForEach-Object {
                $coreShadersFound.Add($_.Name)
            }
        }

        Get-ChildItem -LiteralPath $path -Recurse -Depth 5 | ForEach-Object {
            if ($_.Name.ToLowerInvariant() -match 'xray|x-ray|x_ray|wallhack|cavefinder|orefinder') {
                [void]$xrayInternalHits.Add($_.Name)
            }
        }
    }

    if ($mcmetaText) {
        $mcLower = $mcmetaText.ToLowerInvariant()
        foreach ($sig in $ResourcePackCritical) {
            if ($mcLower.Contains($sig)) {
                Add-Finding -Severity 'CRITICAL' -Category 'RESOURCEPACK' `
                    -Reason "Внутри pack.mcmeta обнаружена X-Ray/чит сигнатура ('$sig')" `
                    -TargetPath $path `
                    -Details "Ресурспак может быть переименован!"
                break
            }
        }
    }

    if ($xrayInternalHits.Count -gt 0) {
        $sample = ($xrayInternalHits | Select-Object -First 5) -join ', '
        Add-Finding -Severity 'CRITICAL' -Category 'RESOURCEPACK' `
            -Reason "Внутри ресурспака найдены файлы X-Ray ($sample)" `
            -TargetPath $path
    }

    if ($xrayInvisibleBlocks.Count -ge 2) {
        $blocksList = ($xrayInvisibleBlocks | Select-Object -First 8) -join ', '
        Add-Finding -Severity 'CRITICAL' -Category 'RESOURCEPACK' `
            -Reason "ОБНАРУЖЕН X-RAY ПАК! Сделаны невидимыми $($xrayInvisibleBlocks.Count) блоков породы" `
            -TargetPath $path `
            -Details "Невидимые блоки: $blocksList (ловит даже переименованные X-Ray паки!)"
    } elseif ($xrayInvisibleBlocks.Count -eq 1) {
        $blocksList = ($xrayInvisibleBlocks | Select-Object -First 3) -join ', '
        Add-Finding -Severity 'SUSPICIOUS' -Category 'RESOURCEPACK' `
            -Reason "Ресурспак скрывает модель блока ($blocksList)" `
            -TargetPath $path `
            -Details "Возможный частичный X-Ray — проверьте вручную"
    }

    if ($coreShadersFound.Count -gt 0) {
        $shList = ($coreShadersFound | Select-Object -First 5) -join ', '
        Add-Finding -Severity 'SUSPICIOUS' -Category 'RESOURCEPACK' `
            -Reason "Ресурспак содержит кастомные core-шейдеры ($shList)" `
            -TargetPath $path `
            -Details "Core-шейдеры иногда используются для X-Ray / Player ESP / отключения тумана"
    }
}

# ==============================================================================
#  ШАГ 1: ПРОВЕРКА ЗАПУЩЕННЫХ ПРОЦЕССОВ И JAVA / MINECRAFT
# ==============================================================================

function Check-RunningProcesses {
    Write-Section "1/7 Проверка запущенных процессов и Java (Minecraft)"

    $procs = Get-CimInstance Win32_Process
    $javaFound = $false

    foreach ($p in $procs) {
        $pName = if ($p.Name) { $p.Name } else { "" }
        $cmdLine = if ($p.CommandLine) { $p.CommandLine } else { "" }
        $exePath = if ($p.ExecutablePath) { $p.ExecutablePath } else { "" }

        # Пропускаем популярный VPN-прокси xray.exe (Xray-core / v2rayN / Hiddify / Nekoray)
        if ($pName -ieq 'xray.exe') { continue }

        $matchName = Test-NameAgainstCheats -Name $pName -StrictContext $false
        if ($null -ne $matchName) {
            Add-Finding -Severity $matchName.Severity -Category 'PROCESS' `
                -Reason "Запущен подозрительный/читерский процесс: $pName (PID: $($p.ProcessId), совпадение: '$($matchName.Match)')" `
                -TargetPath $exePath `
                -Details $cmdLine
        } elseif ($exePath) {
            $matchPath = Test-NameAgainstCheats -Name $exePath -StrictContext $false
            if ($null -ne $matchPath -and -not (Test-IsInOwnDirectory $exePath)) {
                Add-Finding -Severity $matchPath.Severity -Category 'PROCESS' `
                    -Reason "Процесс запущен из подозрительного пути: $pName (PID: $($p.ProcessId), совпадение: '$($matchPath.Match)')" `
                    -TargetPath $exePath
            }
        }

        if ($pName -match '^autohotkey') {
            Add-Finding -Severity 'SUSPICIOUS' -Category 'PROCESS' `
                -Reason "Запущен AutoHotKey (возможны макросы/автокликер) (PID: $($p.ProcessId))" `
                -TargetPath $exePath `
                -Details $cmdLine
        }

        if ($pName -match '^javaw?\.exe$') {
            $javaFound = $true
            $cmdLower = $cmdLine.ToLowerInvariant()

            $gameDir = ""
            if ($cmdLine -match '--gameDir\s+"([^"]+)"') { $gameDir = $Matches[1] }
            elseif ($cmdLine -match '--gameDir\s+(\S+)') { $gameDir = $Matches[1] }

            Add-Finding -Severity 'INFO' -Category 'MINECRAFT-PROC' `
                -Reason "Обнаружен запущенный процесс $pName (PID: $($p.ProcessId))" `
                -TargetPath $(if ($gameDir) { $gameDir } else { $exePath })

            if ($cmdLower -match '-javaagent:([^\s"]+)') {
                $agent = $Matches[1]
                Add-Finding -Severity 'CRITICAL' -Category 'JVM-AGENT' `
                    -Reason "В запущенном Minecraft используется -javaagent (частый способ инжекта читов!)" `
                    -TargetPath $agent `
                    -Details "PID: $($p.ProcessId)"
            }
            if ($cmdLower -match '-noverify|-xverify:none') {
                Add-Finding -Severity 'SUSPICIOUS' -Category 'JVM-FLAGS' `
                    -Reason "Minecraft запущен с флагом отключения верификации байткода (-noverify)" `
                    -TargetPath $gameDir `
                    -Details "PID: $($p.ProcessId)"
            }

            foreach ($sig in $CriticalSignatures) {
                if ($cmdLower.Contains($sig)) {
                    Add-Finding -Severity 'CRITICAL' -Category 'JVM-CMDLINE' `
                        -Reason "В параметрах запуска Minecraft найдена сигнатура чита ('$sig')!" `
                        -TargetPath $gameDir `
                        -Details "PID: $($p.ProcessId)"
                    break
                }
            }

            if ($gameDir -and (Test-Path -LiteralPath $gameDir)) {
                $script:DynamicGameDirs.Add($gameDir)
            }
        }
    }

    if (-not $javaFound) {
        Write-Host "  Активный процесс javaw.exe (Minecraft) сейчас не запущен." -ForegroundColor DarkGray
    }
}

# ==============================================================================
#  ШАГ 2: ПОИСК ВСЕХ ПАПОК MINECRAFT И ЛАУНЧЕРОВ
# ==============================================================================

$script:DynamicGameDirs = New-Object System.Collections.Generic.List[string]

function Find-MinecraftDirectories {
    Write-Section "2/7 Поиск папок Minecraft, лаунчеров и корневых папок читов"

    $foundDirs = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)

    $candidates = @(
        "$env:APPDATA\.minecraft",
        "$env:APPDATA\.tlauncher",
        "$env:APPDATA\.tlauncher\legacy\Minecraft\game",
        "$env:APPDATA\.tl",
        "$env:USERPROFILE\.lunarclient",
        "$env:APPDATA\Badlion Client",
        "$env:APPDATA\.feather",
        "$env:APPDATA\ATLauncher",
        "$env:APPDATA\gdlauncher_next",
        "$env:APPDATA\.vimeworld",
        "$env:APPDATA\.cristalix",
        "$env:APPDATA\.mcskill",
        "$env:APPDATA\.kaboom",
        "$env:APPDATA\.exclient",
        "$env:APPDATA\.simpleminecraft",
        "C:\Minecraft",
        "C:\Games\Minecraft",
        "D:\Minecraft",
        "D:\Games\Minecraft"
    )

    foreach ($d in $script:DynamicGameDirs) { $candidates += $d }
    foreach ($d in $ExtraPaths) { $candidates += $d }

    foreach ($c in $candidates) {
        if ($c -and (Test-Path -LiteralPath $c)) {
            [void]$foundDirs.Add((Resolve-Path -LiteralPath $c).Path)
        }
    }

    $instanceRoots = @(
        "$env:APPDATA\PrismLauncher\instances",
        "$env:APPDATA\MultiMC\instances",
        "C:\MultiMC\instances",
        "$env:APPDATA\com.modrinth.theseus\profiles",
        "$env:APPDATA\ModrinthApp\profiles",
        "$env:USERPROFILE\curseforge\minecraft\Instances",
        "$env:APPDATA\ATLauncher\instances",
        "$env:APPDATA\.minecraft\versions"
    )

    foreach ($root in $instanceRoots) {
        if (Test-Path -LiteralPath $root) {
            Get-ChildItem -LiteralPath $root -Directory | ForEach-Object {
                $subMc = Join-Path $_.FullName '.minecraft'
                $subMc2 = Join-Path $_.FullName 'minecraft'
                if (Test-Path -LiteralPath $subMc) {
                    [void]$foundDirs.Add($subMc)
                } elseif (Test-Path -LiteralPath $subMc2) {
                    [void]$foundDirs.Add($subMc2)
                } elseif ((Test-Path -LiteralPath (Join-Path $_.FullName 'mods')) -or (Test-Path -LiteralPath (Join-Path $_.FullName 'resourcepacks'))) {
                    [void]$foundDirs.Add($_.FullName)
                }
            }
        }
    }

    # Проверка корневых папок на всех локальных дисках (C:\Nursultan, C:\Celestial, C:\Exclusion и т.д.)
    $drives = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Root -match '^[A-Z]:\\$' }
    foreach ($drv in $drives) {
        Get-ChildItem -LiteralPath $drv.Root -Directory -Force | ForEach-Object {
            $dLower = $_.Name.ToLowerInvariant()
            if ($dLower -in $KnownCheatRootFolders) {
                Add-Finding -Severity 'CRITICAL' -Category 'CHEAT-FOLDER' `
                    -Reason "Обнаружена корневая папка известного чита на диске: $($_.Name)" `
                    -TargetPath $_.FullName `
                    -Details "Изменена: $($_.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'))"
            }
        }
    }

    # Проверка %APPDATA%, %LOCALAPPDATA% и %USERPROFILE% на папки читов
    foreach ($baseDir in @($env:APPDATA, $env:LOCALAPPDATA, $env:USERPROFILE)) {
        if (-not (Test-Path -LiteralPath $baseDir)) { continue }
        Get-ChildItem -LiteralPath $baseDir -Directory -Force | ForEach-Object {
            $dLower = $_.Name.ToLowerInvariant()
            if ($dLower -in $KnownCheatRootFolders) {
                Add-Finding -Severity 'CRITICAL' -Category 'CHEAT-FOLDER' `
                    -Reason "Обнаружена папка чита в профиле пользователя: $($_.Name)" `
                    -TargetPath $_.FullName `
                    -Details "Изменена: $($_.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'))"
            } else {
                $hit = Test-NameAgainstCheats -Name $_.Name -StrictContext $false
                if ($null -ne $hit -and $hit.Severity -eq 'CRITICAL') {
                    Add-Finding -Severity 'CRITICAL' -Category 'CHEAT-FOLDER' `
                        -Reason "Обнаружена папка чита в профиле: $($_.Name) (совпадение: '$($hit.Match)')" `
                        -TargetPath $_.FullName `
                        -Details "Изменена: $($_.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'))"
                }
            }
        }
    }

    $Stats.McDirsFound = $foundDirs.Count
    if ($foundDirs.Count -eq 0) {
        Write-Host "  Стандартные папки Minecraft не найдены. Можно передать путь через -ExtraPaths." -ForegroundColor Yellow
    } else {
        foreach ($dir in $foundDirs) {
            Write-Host "  [+] Найдена папка Minecraft: $dir" -ForegroundColor Green
        }
    }

    return @($foundDirs)
}

# ==============================================================================
#  ШАГ 3-5: ПРОВЕРКА КАЖДОЙ ПАПКИ MINECRAFT
# ==============================================================================

function Scan-MinecraftDirectory {
    param([string]$McDir)

    $hasGameContent = $false
    foreach ($probe in @('mods', 'resourcepacks', 'versions', 'config', 'options.txt', 'logs')) {
        if (Test-Path -LiteralPath (Join-Path $McDir $probe)) { $hasGameContent = $true; break }
    }
    if (-not $hasGameContent) { return }

    Write-Section "3-5/7 Глубокая проверка Minecraft: $McDir"

    $recentThreshold = (Get-Date).AddMinutes(-60)
    $last14Days = (Get-Date).AddDays(-14)

    foreach ($watchSub in @('mods', 'resourcepacks', 'versions', 'config')) {
        $subPath = Join-Path $McDir $watchSub
        if (Test-Path -LiteralPath $subPath) {
            $dirInfo = Get-Item -LiteralPath $subPath -Force
            $modTime = $dirInfo.LastWriteTime
            Write-Host ("  Папка {0,-15} | Последнее изменение: {1}" -f $watchSub, $modTime.ToString("yyyy-MM-dd HH:mm:ss")) -ForegroundColor Gray
            if ($modTime -gt $recentThreshold) {
                Add-Finding -Severity 'SUSPICIOUS' -Category 'RECENT-EDIT' `
                    -Reason "Папка '$watchSub' изменялась менее 60 минут назад ($($modTime.ToString('HH:mm:ss')))!" `
                    -TargetPath $subPath `
                    -Details "Игрок мог удалить читы/ресурспаки прямо перед проверкой"
            }
        }
    }

    # --- Проверка папки mods ---
    $modsDir = Join-Path $McDir 'mods'
    if (Test-Path -LiteralPath $modsDir) {
        $modFiles = Get-ChildItem -LiteralPath $modsDir -Recurse -File -Force
        Write-Host "  Проверка модов ($($modFiles.Count) файлов)..." -ForegroundColor DarkCyan
        foreach ($f in $modFiles) {
            $Stats.FilesScanned++

            if ($f.Attributes -band [System.IO.FileAttributes]::Hidden) {
                Add-Finding -Severity 'SUSPICIOUS' -Category 'HIDDEN-FILE' `
                    -Reason "Скрытый файл внутри папки mods: $($f.Name)" `
                    -TargetPath $f.FullName
            }

            if ($f.Extension -in @('.dll', '.exe', '.bat', '.cmd', '.vbs', '.ps1', '.ahk')) {
                Add-Finding -Severity 'CRITICAL' -Category 'MODS' `
                    -Reason "Исполняемый/библиотечный файл в папке mods: $($f.Name)" `
                    -TargetPath $f.FullName
            }

            $hit = Test-NameAgainstCheats -Name $f.Name -StrictContext $true
            if ($null -ne $hit) {
                Add-Finding -Severity $hit.Severity -Category 'MODS' `
                    -Reason "Подозрительный файл в mods: $($f.Name) (совпадение: '$($hit.Match)')" `
                    -TargetPath $f.FullName `
                    -Details "Размер: $([math]::Round($f.Length / 1KB, 1)) КБ | Изменён: $($f.LastWriteTime.ToString('yyyy-MM-dd HH:mm'))"
            }

            if ($f.Extension -eq '.jar') {
                Inspect-JarFile -JarPath $f.FullName -Category 'MOD-JAR'
            }
        }
    }

    # --- Проверка папки versions ---
    $versionsDir = Join-Path $McDir 'versions'
    if (Test-Path -LiteralPath $versionsDir) {
        $verDirs = Get-ChildItem -LiteralPath $versionsDir -Directory -Force
        Write-Host "  Проверка versions ($($verDirs.Count) версий)..." -ForegroundColor DarkCyan
        foreach ($vd in $verDirs) {
            $Stats.FilesScanned++
            $hit = Test-NameAgainstCheats -Name $vd.Name -StrictContext $true
            if ($null -ne $hit) {
                Add-Finding -Severity $hit.Severity -Category 'VERSIONS' `
                    -Reason "Подозрительная версия Minecraft: $($vd.Name) (совпадение: '$($hit.Match)')" `
                    -TargetPath $vd.FullName
            }

            Get-ChildItem -LiteralPath $vd.FullName -Filter '*.json' -File | ForEach-Object {
                if ($_.Length -lt 2097152) {
                    $jsonRaw = (Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8)
                    if ($jsonRaw) {
                        $jsonLower = $jsonRaw.ToLowerInvariant()
                        if ($jsonLower.Contains('-javaagent')) {
                            Add-Finding -Severity 'CRITICAL' -Category 'VERSIONS' `
                                -Reason "В профиле версии обнаружен -javaagent!" `
                                -TargetPath $_.FullName
                        }
                        foreach ($sig in $CriticalSignatures) {
                            if ($jsonLower.Contains($sig)) {
                                Add-Finding -Severity 'CRITICAL' -Category 'VERSIONS' `
                                    -Reason "В JSON-профиле версии найдена сигнатура чита ('$sig')" `
                                    -TargetPath $_.FullName
                                break
                            }
                        }
                    }
                }
            }
        }
    }

    # --- Проверка папки resourcepacks ---
    $rpDir = Join-Path $McDir 'resourcepacks'
    if (Test-Path -LiteralPath $rpDir) {
        $packs = Get-ChildItem -LiteralPath $rpDir -Force
        Write-Host "  Проверка resourcepacks ($($packs.Count) шт.)..." -ForegroundColor DarkCyan
        foreach ($pack in $packs) {
            $Stats.FilesScanned++
            if ($pack.Attributes -band [System.IO.FileAttributes]::Hidden) {
                Add-Finding -Severity 'SUSPICIOUS' -Category 'RESOURCEPACK' `
                    -Reason "Скрытый ресурспак: $($pack.Name)" `
                    -TargetPath $pack.FullName
            }
            Inspect-ResourcePack -PackItem $pack
        }
    }

    # --- Проверка папки shaderpacks ---
    $spDir = Join-Path $McDir 'shaderpacks'
    if (Test-Path -LiteralPath $spDir) {
        Get-ChildItem -LiteralPath $spDir -Force | ForEach-Object {
            $Stats.FilesScanned++
            $hit = Test-NameAgainstCheats -Name $_.Name -StrictContext $true
            if ($null -ne $hit) {
                Add-Finding -Severity $hit.Severity -Category 'SHADERPACK' `
                    -Reason "Подозрительный шейдерпак: $($_.Name) (совпадение: '$($hit.Match)')" `
                    -TargetPath $_.FullName
            }
        }
    }

    # --- Проверка папки config (включая все .txt/.json/.toml/.yml/.cfg/.properties/.ini) ---
    $cfgDir = Join-Path $McDir 'config'
    if (Test-Path -LiteralPath $cfgDir) {
        Get-ChildItem -LiteralPath $cfgDir -Recurse -Depth 3 -Force | ForEach-Object {
            $Stats.FilesScanned++
            $hit = Test-NameAgainstCheats -Name $_.Name -StrictContext $true
            if ($null -ne $hit) {
                Add-Finding -Severity $hit.Severity -Category 'CONFIG-TRACE' `
                    -Reason "След конфигурации чита/мода в config: $($_.Name) (совпадение: '$($hit.Match)')" `
                    -TargetPath $_.FullName `
                    -Details "Изменён: $($_.LastWriteTime.ToString('yyyy-MM-dd HH:mm')) | Конфиги остаются даже после удаления чита!"
            } elseif ($_.LastWriteTime -gt $last14Days -and $_.Name.ToLowerInvariant() -match $RecentConfigRegex) {
                if (-not (Test-IsWhitelisted -Name $_.Name)) {
                    Add-Finding -Severity 'SUSPICIOUS' -Category 'CONFIG-14D' `
                        -Reason "Недавний подозрительный конфиг/папка (<14 дней): $($_.Name)" `
                        -TargetPath $_.FullName `
                        -Details "Изменён: $($_.LastWriteTime.ToString('yyyy-MM-dd HH:mm'))"
                }
            }
        }
    }

    # --- Проверка корня папки Minecraft ---
    Get-ChildItem -LiteralPath $McDir -Force | ForEach-Object {
        $Stats.FilesScanned++
        $itemLower = $_.Name.ToLowerInvariant()
        if ($itemLower -in $KnownCheatRootFolders) {
            Add-Finding -Severity 'CRITICAL' -Category 'MC-ROOT' `
                -Reason "В корне Minecraft найдена папка/файл чита: $($_.Name)" `
                -TargetPath $_.FullName
        } else {
            $hit = Test-NameAgainstCheats -Name $_.Name -StrictContext $true
            if ($null -ne $hit) {
                Add-Finding -Severity $hit.Severity -Category 'MC-ROOT' `
                    -Reason "Подозрительный объект в корне Minecraft: $($_.Name) (совпадение: '$($hit.Match)')" `
                    -TargetPath $_.FullName
            }
        }
    }

    # --- Проверка options.txt ---
    $optionsFile = Join-Path $McDir 'options.txt'
    if (Test-Path -LiteralPath $optionsFile) {
        $optLines = Get-Content -LiteralPath $optionsFile -Encoding UTF8
        foreach ($line in $optLines) {
            if ($line -match '^resourcePacks:(.+)$') {
                $activePacks = $Matches[1]
                Write-Host "  Активные ресурспаки в options.txt: $activePacks" -ForegroundColor DarkGray
                $apLower = $activePacks.ToLowerInvariant()
                foreach ($sig in $ResourcePackCritical) {
                    if ($apLower.Contains($sig)) {
                        Add-Finding -Severity 'CRITICAL' -Category 'OPTIONS' `
                            -Reason "В options.txt активирован X-Ray/чит ресурспак ('$sig')!" `
                            -TargetPath $optionsFile `
                            -Details $activePacks
                        break
                    }
                }
            }
            if ($line -match '^gamma:([0-9\.]+)$') {
                $gammaVal = 0.0
                if ([double]::TryParse($Matches[1], [System.Globalization.NumberStyles]::Float, [System.Globalization.CultureInfo]::InvariantCulture, [ref]$gammaVal)) {
                    if ($gammaVal -gt 1.5) {
                        Add-Finding -Severity 'SUSPICIOUS' -Category 'OPTIONS' `
                            -Reason "Завышенная яркость (Fullbright через options.txt): gamma = $gammaVal" `
                            -TargetPath $optionsFile
                    }
                }
            }
        }
    }

    # --- Проверка logs/latest.log ---
    $latestLog = Join-Path $McDir 'logs\latest.log'
    if (Test-Path -LiteralPath $latestLog) {
        Write-Host "  Анализ logs\latest.log..." -ForegroundColor DarkCyan
        $logContent = Get-Content -LiteralPath $latestLog -Raw -Encoding UTF8
        if ($logContent) {
            $logLower = $logContent.ToLowerInvariant()
            $logHits = New-Object System.Collections.Generic.HashSet[string]
            foreach ($sig in $CriticalSignatures) {
                if (-not $logLower.Contains($sig)) { continue }
                $pat = "(^|[^a-zа-яё0-9])" + [regex]::Escape($sig) + "([^a-zа-яё0-9]|$)"
                if ($logLower -match $pat) {
                    [void]$logHits.Add($sig)
                }
            }
            if ($logHits.Count -gt 0) {
                $foundList = ($logHits | Select-Object -First 10) -join ', '
                Add-Finding -Severity 'CRITICAL' -Category 'LOG' `
                    -Reason "В latest.log обнаружены упоминания читов: $foundList" `
                    -TargetPath $latestLog
            }
        }
    }
}

# ==============================================================================
#  ШАГ 6: СКАНИРОВАНИЕ ПАПОК ПОЛЬЗОВАТЕЛЯ (DOWNLOADS, DESKTOP, START MENU, DOCS, TEMP)
# ==============================================================================

function Scan-UserLocations {
    Write-Section "6/7 Проверка Загрузок, Рабочего стола, Пуска, Документов и Temp"

    $last14Days = (Get-Date).AddDays(-14)

    $scanTargets = @(
        @{ Label = 'DOWNLOADS';      Path = "$env:USERPROFILE\Downloads"; Depth = 3 },
        @{ Label = 'DESKTOP';        Path = "$env:USERPROFILE\Desktop";   Depth = 3 },
        @{ Label = 'PUBLIC-DESKTOP'; Path = "C:\Users\Public\Desktop";    Depth = 2 },
        @{ Label = 'START-MENU';     Path = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs"; Depth = 3 },
        @{ Label = 'ALL-START-MENU'; Path = "C:\ProgramData\Microsoft\Windows\Start Menu\Programs"; Depth = 3 },
        @{ Label = 'DOCUMENTS';      Path = "$env:USERPROFILE\Documents"; Depth = 3 },
        @{ Label = 'TEMP';           Path = "$env:TEMP";                  Depth = 2 }
    )

    $interestingExts = @('.jar', '.exe', '.dll', '.zip', '.rar', '.7z', '.ahk', '.bat', '.cmd', '.lnk', '.msi', '.class')
    $configExts = @('.txt', '.json', '.toml', '.yml', '.yaml', '.cfg', '.properties', '.ini')

    foreach ($t in $scanTargets) {
        if (-not (Test-Path -LiteralPath $t.Path)) { continue }
        Write-Host "  Сканирование $($t.Label): $($t.Path)..." -ForegroundColor DarkCyan

        $items = Get-ChildItem -LiteralPath $t.Path -Recurse -Depth $t.Depth -Force
        foreach ($item in $items) {
            if (Test-IsInOwnDirectory $item.FullName) { continue }
            $Stats.FilesScanned++

            if ($item.PSIsContainer) {
                $hit = Test-NameAgainstCheats -Name $item.Name -StrictContext $false
                if ($null -ne $hit) {
                    Add-Finding -Severity $hit.Severity -Category $t.Label `
                        -Reason "Подозрительная папка: $($item.Name) (совпадение: '$($hit.Match)')" `
                        -TargetPath $item.FullName `
                        -Details "Изменена: $($item.LastWriteTime.ToString('yyyy-MM-dd HH:mm'))"
                }
                continue
            }

            $ext = $item.Extension.ToLowerInvariant()

            # Скрипты AutoHotKey
            if ($ext -eq '.ahk') {
                Add-Finding -Severity 'SUSPICIOUS' -Category $t.Label `
                    -Reason "Найден скрипт AutoHotKey (возможный макрос/автокликер): $($item.Name)" `
                    -TargetPath $item.FullName
            }

            # Проверка ярлыков (.lnk) — проверяем И имя ярлыка, И куда он реально ведёт!
            if ($ext -eq '.lnk') {
                $lnkNameHit = Test-NameAgainstCheats -Name ($item.BaseName) -StrictContext $false
                $lnkTarget = Resolve-LnkTarget -LnkPath $item.FullName
                if ($null -ne $lnkNameHit) {
                    Add-Finding -Severity $lnkNameHit.Severity -Category "$($t.Label)-LNK" `
                        -Reason "Ярлык чита/лаунчера: $($item.Name) (совпадение: '$($lnkNameHit.Match)')" `
                        -TargetPath $item.FullName `
                        -Details $(if ($lnkTarget) { "Ведёт на: $lnkTarget" } else { "" })
                } elseif ($lnkTarget) {
                    $lnkTargetHit = Test-NameAgainstCheats -Name $lnkTarget -StrictContext $false
                    if ($null -ne $lnkTargetHit -and -not (Test-IsInOwnDirectory $lnkTarget)) {
                        Add-Finding -Severity $lnkTargetHit.Severity -Category "$($t.Label)-LNK" `
                            -Reason "Ярлык '$($item.Name)' ведёт на чит-файл! (совпадение: '$($lnkTargetHit.Match)')" `
                            -TargetPath $item.FullName `
                            -Details "Реальная цель: $lnkTarget"
                    }
                }
                continue
            }

            # Исполняемые файлы, архивы и моды
            if ($ext -in $interestingExts) {
                $hit = Test-NameAgainstCheats -Name $item.Name -StrictContext ($ext -eq '.jar')
                if ($null -ne $hit) {
                    Add-Finding -Severity $hit.Severity -Category $t.Label `
                        -Reason "Найден подозрительный файл: $($item.Name) (совпадение: '$($hit.Match)')" `
                        -TargetPath $item.FullName `
                        -Details "Изменён: $($item.LastWriteTime.ToString('yyyy-MM-dd HH:mm'))"
                }

                if ($ext -eq '.jar' -and $t.Label -in @('DOWNLOADS', 'DESKTOP')) {
                    Inspect-JarFile -JarPath $item.FullName -Category "$($t.Label)-JAR"
                }
            }

            # Конфиги за последние 14 дней (.txt, .json, .toml, .yml, .cfg, .properties, .ini)
            if ($ext -in $configExts -and $item.LastWriteTime -gt $last14Days) {
                if ($item.Name.ToLowerInvariant() -match $RecentConfigRegex -and -not (Test-IsWhitelisted -Name $item.Name)) {
                    Add-Finding -Severity 'SUSPICIOUS' -Category "$($t.Label)-CFG14D" `
                        -Reason "Подозрительный конфиг за последние 14 дней: $($item.Name)" `
                        -TargetPath $item.FullName `
                        -Details "Изменён: $($item.LastWriteTime.ToString('yyyy-MM-dd HH:mm'))"
                }
            }
        }
    }
}

# ==============================================================================
#  ШАГ 7: СЛЕДЫ В СИСТЕМЕ (RECENT, PREFETCH, КОРЗИНА)
# ==============================================================================

function Scan-SystemTraces {
    Write-Section "7/7 Проверка системных следов (Recent, Prefetch, Корзина)"

    # 1. Windows Recent
    $recentDir = "$env:APPDATA\Microsoft\Windows\Recent"
    if (Test-Path -LiteralPath $recentDir) {
        $recentItems = Get-ChildItem -LiteralPath $recentDir -File -Force
        Write-Host "  Проверка Recent ($($recentItems.Count) записей)..." -ForegroundColor DarkCyan
        foreach ($r in $recentItems) {
            $Stats.FilesScanned++
            $cleanName = $r.Name -replace '\.lnk$', ''
            $hit = Test-NameAgainstCheats -Name $cleanName -StrictContext $false
            if ($null -ne $hit) {
                Add-Finding -Severity $hit.Severity -Category 'RECENT' `
                    -Reason "Недавно открывался файл/папка чита: $cleanName (совпадение: '$($hit.Match)')" `
                    -TargetPath $r.FullName `
                    -Details "Открыт: $($r.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'))"
            }
        }
    }

    # 2. Windows Prefetch
    $prefetchDir = "C:\Windows\Prefetch"
    if (Test-Path -LiteralPath $prefetchDir) {
        $pfItems = Get-ChildItem -LiteralPath $prefetchDir -Filter '*.pf' -File -Force
        if ($pfItems.Count -gt 0) {
            Write-Host "  Проверка Prefetch ($($pfItems.Count) записей)..." -ForegroundColor DarkCyan
            foreach ($pf in $pfItems) {
                $Stats.FilesScanned++
                $exeBase = ($pf.Name -split '-')[0]
                if ($exeBase -ieq 'XRAY.EXE') { continue }
                $hit = Test-NameAgainstCheats -Name $exeBase -StrictContext $false
                if ($null -ne $hit) {
                    Add-Finding -Severity $hit.Severity -Category 'PREFETCH' `
                        -Reason "След запуска чит-программы/инжектора в Prefetch: $exeBase (совпадение: '$($hit.Match)')" `
                        -TargetPath $pf.FullName `
                        -Details "Последний запуск: $($pf.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'))"
                }
            }
        } else {
            Write-Host "  Prefetch недоступен (для проверки Prefetch запустите скрипт от имени Администратора)." -ForegroundColor Yellow
        }
    }

    # 3. Корзина (Recycle Bin)
    Write-Host "  Проверка Корзины (Recycle Bin)..." -ForegroundColor DarkCyan
    try {
        $shell = New-Object -ComObject Shell.Application
        $recycleBin = $shell.Namespace(10)
        $binItems = $recycleBin.Items()
        $binCount = $binItems.Count
        if ($binCount -eq 0) {
            Write-Host "  Корзина пуста (если очищена прямо перед проверкой — обратите внимание)." -ForegroundColor DarkGray
        } else {
            foreach ($bi in $binItems) {
                $bName = $bi.Name
                $bPath = $bi.Path
                $ext = [System.IO.Path]::GetExtension($bName).ToLowerInvariant()
                $hit = Test-NameAgainstCheats -Name $bName -StrictContext ($ext -in @('.jar', '.zip'))
                if ($null -ne $hit) {
                    Add-Finding -Severity $hit.Severity -Category 'RECYCLE-BIN' `
                        -Reason "В Корзине найден подозрительный/читерский файл: $bName (совпадение: '$($hit.Match)')" `
                        -TargetPath $bPath
                } elseif ($ext -eq '.jar') {
                    Add-Finding -Severity 'SUSPICIOUS' -Category 'RECYCLE-BIN' `
                        -Reason "В Корзине обнаружен удалённый .jar мод: $bName" `
                        -TargetPath $bPath
                }
            }
        }
    } catch {
        Write-Host "  Не удалось прочитать Корзину." -ForegroundColor DarkGray
    }
}

# ==============================================================================
#  ШАГ 8: ПОЛНОЕ СКАНИРОВАНИЕ ВСЕХ ДИСКОВ (C:\, D:\, E:\ И СЪЁМНЫЕ ДИСКИ)
# ==============================================================================

# Компилируем единый быстрый regex для полного сканирования дисков
$script:FullDiskCriticalWords = @(
    $CriticalSignatures | Where-Object {
        $_.Length -ge 4 -and $_ -notin @('.nur', '.wex', '.akr', 'auto', 'fly', 'esp', 'bot', 'hit', 'reach', 'swap', 'cheat')
    }
)
$script:FullDiskRegex = [regex]::new(
    '(^|[^a-zа-яё0-9])(' + (($script:FullDiskCriticalWords | ForEach-Object { [regex]::Escape($_) }) -join '|') + ')([^a-zа-яё0-9]|$)',
    [System.Text.RegularExpressions.RegexOptions]::Compiled -bor [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
)

function Scan-AllDrives {
    param([string[]]$AlreadyScannedMcDirs)

    Write-Section "8/8 Полное сканирование всех дисков (C:, D:, E: и флешки)"

    $scannedMcSet = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($d in $AlreadyScannedMcDirs) { [void]$scannedMcSet.Add($d.TrimEnd('\')) }

    $extraMcDiscovered = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    $reportedPaths = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($f in $Findings) {
        if ($f.Path) { [void]$reportedPaths.Add($f.Path) }
    }

    # Системные и сборочные папки, которые безопасно пропускаем для высокой скорости
    $skipDirNames = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($sn in @(
        'Windows', '$Recycle.Bin', 'System Volume Information', 'Recovery', 'PerfLogs',
        'MSOCache', 'WinSxS', 'Package Cache', 'Installer', 'DriverStore', 'WindowsApps',
        'node_modules', '.git', '__pycache__', '.venv', 'venv', '.gradle', '.m2', '.cargo',
        'SteamLibrary', 'Epic Games', 'Riot Games', 'Ubisoft Game Launcher', 'Origin Games',
        'EA Games', 'NVIDIA Corporation', 'AMD', 'Intel', 'Microsoft Visual Studio',
        'Windows Defender', 'WindowsPowerShell', 'PowerShell', 'dotnet', 'JetBrains',
        'Google', 'Mozilla Firefox', 'Yandex', 'Opera', 'Discord', 'Telegram Desktop',
        'Spotify', 'Image-Line', 'FL Studio', 'Cache', 'Code Cache', 'GPUCache', 'ShaderCache', 'CrashDumps'
    )) { [void]$skipDirNames.Add($sn) }

    $targetExts = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($ex in @('.exe', '.jar', '.dll', '.zip', '.rar', '.7z', '.ahk', '.lnk')) { [void]$targetExts.Add($ex) }

    $drives = [System.IO.DriveInfo]::GetDrives() | Where-Object {
        $_.IsReady -and ($_.DriveType -eq [System.IO.DriveType]::Fixed -or $_.DriveType -eq [System.IO.DriveType]::Removable)
    }

    $stack = New-Object System.Collections.Generic.Stack[string]

    foreach ($drv in $drives) {
        $root = $drv.RootDirectory.FullName
        Write-Host ("  Сканирование диска {0} ({1}, {2} ГБ)..." -f $root, $drv.DriveType, [math]::Round($drv.TotalSize / 1GB, 0)) -ForegroundColor DarkCyan
        $stack.Push($root)

        while ($stack.Count -gt 0) {
            $curDir = $stack.Pop()
            if (Test-IsInOwnDirectory $curDir) { continue }

            # Проверяем подпапки
            try {
                foreach ($subDir in [System.IO.Directory]::EnumerateDirectories($curDir)) {
                    $subName = [System.IO.Path]::GetFileName($subDir)
                    if ($skipDirNames.Contains($subName)) { continue }

                    # Пропускаем повторные точки (симлинки/junctions) чтобы не зациклиться
                    try {
                        $attrs = [System.IO.File]::GetAttributes($subDir)
                        if (($attrs -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) { continue }
                    } catch { continue }

                    $Stats.FilesScanned++

                    # Автообнаружение скрытых/нестандартных папок Minecraft на любом диске!
                    if ($subName -ieq 'resourcepacks' -or $subName -ieq 'mods') {
                        $parentMc = $curDir.TrimEnd('\')
                        if (-not $scannedMcSet.Contains($parentMc)) {
                            $hasMcSiblings = (Test-Path -LiteralPath (Join-Path $parentMc 'options.txt')) -or
                                             (Test-Path -LiteralPath (Join-Path $parentMc 'versions')) -or
                                             (Test-Path -LiteralPath (Join-Path $parentMc 'resourcepacks')) -or
                                             (Test-Path -LiteralPath (Join-Path $parentMc 'saves'))
                            if ($hasMcSiblings) {
                                [void]$extraMcDiscovered.Add($parentMc)
                            }
                        }
                    }

                    # Проверка названия папки на явные чит-сигнатуры
                    if (-not $reportedPaths.Contains($subDir) -and -not (Test-IsWhitelisted -Name $subName)) {
                        $dm = $script:FullDiskRegex.Match($subName)
                        if ($dm.Success) {
                            [void]$reportedPaths.Add($subDir)
                            Add-Finding -Severity 'CRITICAL' -Category "DISK-$($drv.Name.Substring(0,1))" `
                                -Reason "Найдена подозрительная/читерская папка: $subName (совпадение: '$($dm.Groups[2].Value)')" `
                                -TargetPath $subDir
                        }
                    }

                    $stack.Push($subDir)
                }
            } catch {}

            # Проверяем файлы целевых расширений
            try {
                foreach ($filePath in [System.IO.Directory]::EnumerateFiles($curDir)) {
                    $ext = [System.IO.Path]::GetExtension($filePath)
                    if (-not $targetExts.Contains($ext)) { continue }

                    $Stats.FilesScanned++
                    if ($reportedPaths.Contains($filePath)) { continue }

                    $fName = [System.IO.Path]::GetFileName($filePath)
                    if (Test-IsWhitelisted -Name $fName) { continue }

                    # Игнорируем VPN xray.exe вне папок Minecraft
                    if ($fName -ieq 'xray.exe') { continue }

                    $fm = $script:FullDiskRegex.Match($fName)
                    if ($fm.Success) {
                        [void]$reportedPaths.Add($filePath)
                        Add-Finding -Severity 'CRITICAL' -Category "DISK-$($drv.Name.Substring(0,1))" `
                            -Reason "Найден файл чита на диске: $fName (совпадение: '$($fm.Groups[2].Value)')" `
                            -TargetPath $filePath
                    }
                }
            } catch {}
        }
    }

    # Если на дисках C:/D:/E:/флешках нашли скрытые/дополнительные папки Minecraft — делаем их полную проверку!
    foreach ($hiddenMc in $extraMcDiscovered) {
        if (-not $scannedMcSet.Contains($hiddenMc)) {
            [void]$scannedMcSet.Add($hiddenMc)
            $Stats.McDirsFound++
            Write-Host "  [+] Найдена дополнительная/скрытая папка Minecraft: $hiddenMc" -ForegroundColor Magenta
            Scan-MinecraftDirectory -McDir $hiddenMc
        }
    }
}

# ==============================================================================
#  ИТОГОВЫЙ ОТЧЁТ И СОХРАНЕНИЕ ЛОГА
# ==============================================================================

function Show-SummaryAndSave {
    $elapsed = [math]::Round(((Get-Date) - $StartTime).TotalSeconds, 1)
    $critList = @($Findings | Where-Object { $_.Severity -eq 'CRITICAL' })
    $suspList = @($Findings | Where-Object { $_.Severity -eq 'SUSPICIOUS' })

    Write-Host ""
    Write-Host "========================================================================" -ForegroundColor Cyan
    Write-Host "                    ИТОГОВЫЙ СПИСОК НАХОДОК" -ForegroundColor White
    Write-Host "========================================================================" -ForegroundColor Cyan

    if ($critList.Count -gt 0) {
        Write-Host ""
        Write-Host "  [CRITICAL — ЯВНЫЕ ЧИТЫ / МАСКИРОВКА / X-RAY ($($critList.Count))]:" -ForegroundColor Red
        $i = 1
        foreach ($f in $critList) {
            Write-Host ("  {0,2}. [{1}] {2}" -f $i, $f.Category, $f.Reason) -ForegroundColor Red
            if ($f.Path) { Write-Host ("      Путь: {0}" -f $f.Path) -ForegroundColor DarkGray }
            $i++
        }
    }

    if ($suspList.Count -gt 0) {
        Write-Host ""
        Write-Host "  [SUSPICIOUS — ПОДОЗРИТЕЛЬНЫЕ ФАЙЛЫ / СЛЕДЫ ($($suspList.Count))]:" -ForegroundColor Yellow
        $i = 1
        foreach ($f in $suspList) {
            Write-Host ("  {0,2}. [{1}] {2}" -f $i, $f.Category, $f.Reason) -ForegroundColor Yellow
            if ($f.Path) { Write-Host ("      Путь: {0}" -f $f.Path) -ForegroundColor DarkGray }
            $i++
        }
    }

    Write-Host ""
    Write-Host "========================================================================" -ForegroundColor Cyan
    Write-Host "                         ИТОГИ ПРОВЕРКИ" -ForegroundColor White
    Write-Host "========================================================================" -ForegroundColor Cyan
    Write-Host ("  Время проверки        : {0} сек." -f $elapsed) -ForegroundColor Gray
    Write-Host ("  Найдено папок MC      : {0}" -f $Stats.McDirsFound) -ForegroundColor Gray
    Write-Host ("  Проверено файлов      : {0}" -f $Stats.FilesScanned) -ForegroundColor Gray
    Write-Host ("  Разобрано JAR-модов   : {0}" -f $Stats.JarsInspected) -ForegroundColor Gray
    Write-Host ("  Проверено ресурспаков : {0}" -f $Stats.ResourcePacksInspected) -ForegroundColor Gray
    Write-Host ""
    Write-Host ("  [CRITICAL]   Явные читы / маскировка / X-Ray : {0}" -f $critList.Count) -ForegroundColor $(if ($critList.Count -gt 0) { "Red" } else { "Green" })
    Write-Host ("  [SUSPICIOUS] Подозрительные файлы / следы    : {0}" -f $suspList.Count) -ForegroundColor $(if ($suspList.Count -gt 0) { "Yellow" } else { "Green" })
    Write-Host ""

    if ($critList.Count -gt 0) {
        Write-Host "  >>> ВЕРДИКТ: ОБНАРУЖЕНЫ ПРИЗНАКИ ЧИТОВ! Требуется ручная проверка! <<<" -ForegroundColor Red
    } elseif ($suspList.Count -gt 0) {
        Write-Host "  >>> ВЕРДИКТ: ЕСТЬ ПОДОЗРИТЕЛЬНЫЕ НАХОДКИ. Проверьте пункты выше! <<<" -ForegroundColor Yellow
    } else {
        Write-Host "  >>> ВЕРДИКТ: ЧИСТО (явных читов и X-Ray не обнаружено) <<<" -ForegroundColor Green
    }
    Write-Host "========================================================================" -ForegroundColor Cyan

    if (-not $NoReport) {
        $reportsDir = Join-Path $ScriptDir 'checker_reports'
        if (-not (Test-Path -LiteralPath $reportsDir)) {
            New-Item -ItemType Directory -Path $reportsDir -Force | Out-Null
        }
        $reportFile = Join-Path $reportsDir ("report_{0}_{1}.txt" -f $env:USERNAME, (Get-Date -Format "yyyy-MM-dd_HH-mm-ss"))

        $sb = New-Object System.Text.StringBuilder
        [void]$sb.AppendLine("MINECRAFT CLAN CHEAT CHECKER REPORT v2.5")
        [void]$sb.AppendLine("Date: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | User: $env:USERNAME | PC: $env:COMPUTERNAME")
        [void]$sb.AppendLine("Stats: McDirs=$($Stats.McDirsFound), Files=$($Stats.FilesScanned), JARs=$($Stats.JarsInspected), ResourcePacks=$($Stats.ResourcePacksInspected)")
        [void]$sb.AppendLine("Summary: CRITICAL=$($critList.Count), SUSPICIOUS=$($suspList.Count)")
        [void]$sb.AppendLine("=" * 72)

        foreach ($f in $Findings) {
            if ($f.Severity -eq 'INFO') { continue }
            [void]$sb.AppendLine("[$($f.Severity)] [$($f.Category)] $($f.Reason)")
            if ($f.Path)    { [void]$sb.AppendLine("    Path   : $($f.Path)") }
            if ($f.Details) { [void]$sb.AppendLine("    Details: $($f.Details)") }
        }

        [System.IO.File]::WriteAllText($reportFile, $sb.ToString(), [System.Text.Encoding]::UTF8)
        Write-Host "  Отчёт сохранён: $reportFile" -ForegroundColor DarkGray
    }
}

# ==============================================================================
#  ТОЧКА ВХОДА
# ==============================================================================

Write-Banner
Check-RunningProcesses
$mcDirs = Find-MinecraftDirectories
foreach ($dir in $mcDirs) {
    Scan-MinecraftDirectory -McDir $dir
}
Scan-UserLocations
Scan-SystemTraces
if (-not $Quick) {
    Scan-AllDrives -AlreadyScannedMcDirs $mcDirs
} else {
    Write-Host "`n  [Быстрый режим] Полное сканирование дисков пропущено (уберите -Quick для полной проверки)." -ForegroundColor DarkGray
}
Show-SummaryAndSave
