# Installed ZombieBuddy First-Party Class Catalog

Generated from `6dd95cedce60f03bf8b8cefd0d19eb156230e0d54bffa07de9da5212a06c7be6` at 2026-07-14T10:59:30.171878+00:00.

Bundled ByteBuddy, BouncyCastle, Gson, and ClassGraph classes remain in the full decompilation and search index but are separated from ZombieBuddy-owned classes here.

## `me.zed_0xff.zombie_buddy.Accessor`

- `Accessor()` (decompiled line 21)
- `klass(String className)` (decompiled line 24)
- `klass(Class<?> cls)` (decompiled line 28)
- `klass(Object obj)` (decompiled line 32)
- `tryGet(Object obj, String fieldName, T defaultValue)` (decompiled line 36)
- `tryGet(Object obj, Field field, T defaultValue)` (decompiled line 46)
- `trySet(Object obj, String fieldName, T value)` (decompiled line 62)
- `trySet(Object obj, Field field, T value)` (decompiled line 72)
- `findClass(String ... classNames)` (decompiled line 89)
- `findField(Class<?> cls, String ... fieldNames)` (decompiled line 109)
- `findField(String className, String ... fieldNames)` (decompiled line 121)
- `findFieldCached(Class<?> cls, String fieldName)` (decompiled line 134)
- `findFieldUncached(Class<?> cls, String fieldName)` (decompiled line 139)
- `findMethodsByName(Class<?> cls, String methodName)` (decompiled line 151)
- `findNoArgMethod(Class<?> cls, String methodName)` (decompiled line 165)
- `findExactMethod(Class<?> cls, String methodName, Class<?> ... parameterTypes)` (decompiled line 169)
- `buildFindMethodCacheKey(Class<?> cls, String methodName, Class<?>[] parameterTypes)` (decompiled line 174)
- `findMethodUncached(Class<?> cls, String methodName, Class<?>[] parameterTypes)` (decompiled line 187)
- `hasPublicMethod(Object obj, String methodName)` (decompiled line 202)
- `callNoArg(Object obj, String methodName)` (decompiled line 217)
- `callExact(Object obj, String methodName, Class<?>[] parameterTypes, Object ... args)` (decompiled line 221)
- `callByName(Object obj, String methodName, Object ... args)` (decompiled line 233)
- `of(Object value)` (decompiled line 275)
- `field(String fieldName)` (decompiled line 279)
- `staticField(String fieldName)` (decompiled line 286)
- `getInstance()` (decompiled line 298)
- `call(String methodName, Object ... args)` (decompiled line 306)
- `as(Class<T> type)` (decompiled line 318)
- `asObject()` (decompiled line 325)
- `orElse(Object defaultValue)` (decompiled line 329)
- `isPresent()` (decompiled line 333)

## `me.zed_0xff.zombie_buddy.Agent`

- `premain(String agentArgs, Instrumentation inst)` (decompiled line 27)
- `isExperimental()` (decompiled line 113)
- `configDir()` (decompiled line 117)
- `exitOnGameInitComplete()` (decompiled line 125)
- `lambda$premain$1(String propertyPrefix, String key)` (decompiled line 132)
- `lambda$premain$0(String propertyPrefix, String key)` (decompiled line 139)

## `me.zed_0xff.zombie_buddy.Callbacks`

- `Callbacks()` (decompiled line 14)
- `register(Runnable callback)` (decompiled line 28)
- `run()` (decompiled line 34)

## `me.zed_0xff.zombie_buddy.Config`

- `Config(List<SteamWorkshop.SteamID64> trusted_authors, Map<String, PreloadMod> preload_mods, boolean auto_fix_mod_order, boolean fix_approval_dialog_cursor)` (decompiled line 22)
- `Config()` (decompiled line 31)
- `jsonPath()` (decompiled line 35)
- `load()` (decompiled line 39)
- `save(Config config)` (decompiled line 58)
- `defaultConfig()` (decompiled line 70)
- `trustsAuthor(SteamWorkshop.SteamID64 authorId)` (decompiled line 74)
- `withTrustedAuthor(SteamWorkshop.SteamID64 authorId)` (decompiled line 78)
- `withoutTrustedAuthor(SteamWorkshop.SteamID64 authorId)` (decompiled line 82)
- `withPreloadMod(String id, PreloadMod mod)` (decompiled line 86)
- `withoutPreloadMod(String id)` (decompiled line 90)
- `withAutoFixModOrder(boolean value)` (decompiled line 94)
- `withFixApprovalDialogCursor(boolean value)` (decompiled line 101)
- `withTrustedAuthor(SteamWorkshop.SteamID64 authorId, boolean trusted)` (decompiled line 108)
- `withTrustedAuthors(List<SteamWorkshop.SteamID64> trustedAuthors)` (decompiled line 121)
- `withPreloadMod(String id, PreloadMod mod, boolean enabled)` (decompiled line 125)
- `withPreloadMods(Map<String, PreloadMod> preloadMods)` (decompiled line 138)
- `normalizeTrustedAuthors(List<SteamWorkshop.SteamID64> input)` (decompiled line 142)
- `normalizePreloadMods(Map<String, PreloadMod> input)` (decompiled line 153)
- `isValidPreloadMod(PreloadMod mod)` (decompiled line 165)
- `PreloadMod(Path infPath, Path jarPath)` (decompiled line 169)

## `me.zed_0xff.zombie_buddy.DirHider`

- `setEnabled(boolean enabled)` (decompiled line 17)
- `isEnabled()` (decompiled line 21)
- `shouldHideName(String name)` (decompiled line 25)
- `shouldHidePath(Path path, CMP_MODE mode)` (decompiled line 29)
- `shouldHide(File file)` (decompiled line 58)
- `shouldHide(File base, String relPath)` (decompiled line 62)
- `shouldHide(URI base, File relPath)` (decompiled line 72)

## `me.zed_0xff.zombie_buddy.EventsAPI`

- `init()` (decompiled line 34)
- `getAll()` (decompiled line 56)
- `getByName(String eventName)` (decompiled line 70)
- `getByFile(String filename)` (decompiled line 84)

## `me.zed_0xff.zombie_buddy.Exposer`

- `hasGlobalLuaMethod(Class<?> cls)` (decompiled line 40)
- `addClassWithGlobalLuaMethod(Class<?> cls)` (decompiled line 49)
- `getClassesWithGlobalLuaMethod()` (decompiled line 55)
- `exposeClassToLua(Class<?> cls)` (decompiled line 59)
- `exposeClassToLua(String className)` (decompiled line 64)
- `exposeClass(Class<?> cls)` (decompiled line 69)
- `exposeClass(Class<?> cls, String name)` (decompiled line 74)
- `exposeClassNow(Class<?> cls)` (decompiled line 84)
- `exposeClass(String className)` (decompiled line 110)
- `exposeMethod(Class<?> cls, String methodName)` (decompiled line 120)
- `exposeMethod(String className, String methodName)` (decompiled line 131)
- `getExposedClasses()` (decompiled line 144)
- `isClassExposed(Class<?> cls)` (decompiled line 148)
- `afterExposeAll()` (decompiled line 152)
- `exposeMethodNow(Class<?> cls, String methodName)` (decompiled line 202)
- `isStatic(Member member)` (decompiled line 232)
- `getOrCreateParentTable(KahluaTable root, String path)` (decompiled line 236)
- `leafName(String path)` (decompiled line 257)
- `newInstanceForGlobalLuaMethods(Class<?> cls)` (decompiled line 265)
- `exposeAnnotatedClasses(String packageName)` (decompiled line 274)
- `exposeAnnotatedClasses(ScanResult scanResult, String packageName)` (decompiled line 280)
- `name()` (decompiled line 304)

## `me.zed_0xff.zombie_buddy.JarBatchApprovalProtocol`

- `writeRequest(Path path, List<Entry> entries)` (decompiled line 28)
- `readRequest(Path path)` (decompiled line 33)
- `writeResponse(Path path, List<Entry> entries)` (decompiled line 44)
- `readResponse(Path path)` (decompiled line 49)
- `ZBSignature(boolean valid, SteamWorkshop.SteamID64 authorSteamId, String notice)` (decompiled line 112)
- `none()` (decompiled line 117)
- `invalid()` (decompiled line 121)
- `unsigned()` (decompiled line 125)
- `SteamBan(String reason)` (decompiled line 130)

## `me.zed_0xff.zombie_buddy.JarDecisionTable`

- `get(String sha256)` (decompiled line 14)
- `put(String sha256, Boolean decision)` (decompiled line 18)
- `contains(String sha256)` (decompiled line 24)
- `hashes()` (decompiled line 28)
- `isEmpty()` (decompiled line 32)
- `size()` (decompiled line 36)
- `copy()` (decompiled line 40)
- `equals(Object o)` (decompiled line 46)
- `hashCode()` (decompiled line 57)

## `me.zed_0xff.zombie_buddy.JavaModInfo`

- `JavaModInfo(Path infPath, Path jarPath, String javaPkgName, String zbVersionMin, String zbVersionMax, String displayName, boolean javaPreload)` (decompiled line 18)
- `getWorkshopItemID()` (decompiled line 22)
- `workshopItemIdFromInfPath(Path path)` (decompiled line 26)
- `workshopItemIdFromSteamPath(Path path)` (decompiled line 43)
- `workshopItemIdFromWorkshopTxtIn(Path dir)` (decompiled line 63)
- `trimmedValue(String line)` (decompiled line 86)
- `versionMismatchMessage(String minVersion, String maxVersion)` (decompiled line 90)
- `validateAndCreate(ParsedValues parsed, Path infPath, Path infDir, Path jarDir, boolean bLogMissingJar)` (decompiled line 94)
- `parseModInfoFile(Path infPath)` (decompiled line 128)
- `parse(Path modDir)` (decompiled line 190)
- `javaPkgNameFrom(Path infPath)` (decompiled line 204)
- `parse(String modDirPath)` (decompiled line 209)
- `parseMerged(Path commonDir, Path versionDir)` (decompiled line 216)
- `parseMerged(String commonDirStr, String versionDirStr)` (decompiled line 231)
- `isVersionInRange(String currentVersion, String minVersion, String maxVersion)` (decompiled line 241)
- `ParsedValues(String jarFilePath, String javaPkgName, String zbVersionMin, String zbVersionMax, String displayName, boolean javaPreload)` (decompiled line 251)

## `me.zed_0xff.zombie_buddy.KnownAuthors`

- `KnownAuthors()` (decompiled line 43)
- `cachePath()` (decompiled line 46)
- `loadAuthors()` (decompiled line 50)
- `loadSteamIdToDisplayName()` (decompiled line 67)
- `loadAuthorEntries()` (decompiled line 77)
- `verifySignature(String body)` (decompiled line 81)
- `hexToBytes(String hex)` (decompiled line 117)
- `writeCache(String body)` (decompiled line 129)
- `readCache()` (decompiled line 139)
- `fetchRemoteBody()` (decompiled line 152)
- `parseAuthorsJSON(String body)` (decompiled line 171)

## `me.zed_0xff.zombie_buddy.Loader`

- `setPolicy(String value)` (decompiled line 87)
- `getPolicy()` (decompiled line 103)
- `zbsSignatureChecksEnabled()` (decompiled line 107)
- `loadZBSContext(Iterable<SteamWorkshop.WorkshopItemID> workshopIds)` (decompiled line 111)
- `zbsCheck(Path jarPath, String hash, SteamWorkshop.WorkshopItemID workshopItemId, ZBSContext ctx)` (decompiled line 120)
- `zbsBlocked(ZBSVerifier.CheckResult r)` (decompiled line 127)
- `initConfig()` (decompiled line 131)
- `configureApprovalFrontend(String value)` (decompiled line 139)
- `approvalFrontend()` (decompiled line 152)
- `lookupJarDecision(JarDecisionTable disk, String sha256)` (decompiled line 168)
- `applySessionDecisions(JarDecisionTable approvals)` (decompiled line 175)
- `getActiveJavaMods()` (decompiled line 181)
- `buildJarDecisionTable(List<ModApprovalsStore.ModEntry> mods)` (decompiled line 185)
- `isDecisionStored(String jarHash, Boolean decision)` (decompiled line 194)
- `copyStoredEntries(List<ModApprovalsStore.ModEntry> entries)` (decompiled line 205)
- `storeDecision(String jarHash, boolean allow, String modId, SteamWorkshop.WorkshopItemID workshopId, SteamWorkshop.SteamID64 authorId)` (decompiled line 217)
- `isJarAllowedByPolicy(String modId, JavaModInfo jModInfo, JarDecisionTable disk, String hash)` (decompiled line 240)
- `applyBatchApprovalLines(List<JarBatchApprovalProtocol.Entry> entries, JarDecisionTable disk)` (decompiled line 268)
- `isAuthorTrusted(SteamWorkshop.SteamID64 sid)` (decompiled line 296)
- `storeTrustedAuthor(SteamWorkshop.SteamID64 sid)` (decompiled line 303)
- `removeTrustedAuthor(SteamWorkshop.SteamID64 sid)` (decompiled line 314)
- `preloadMods()` (decompiled line 325)
- `PreloadEntry(String id, String javaPkgName, Path canJarPath, String hash, SteamWorkshop.WorkshopItemID workshopItemId)` (decompiled line 329)
- `addJarToClasspath(Path jarPath, String packageName, String approvedHash)` (decompiled line 382)
- `untrustAuthorForBannedMod(String modId, Path jarPath, String hash, SteamWorkshop.WorkshopItemID workshopItemId, boolean steamBanned, Map<SteamWorkshop.WorkshopItemID, SteamWorkshop.ItemDetails> workshopDetailsById)` (decompiled line 434)
- `authorDisplayName(SteamWorkshop.SteamID64 sid, Map<SteamWorkshop.SteamID64, KnownAuthors.AuthorEntry> knownAuthors)` (decompiled line 445)
- `autoFixModOrder(ArrayList<String> mods)` (decompiled line 453)
- `pinnedModIndices(List<String> mods)` (decompiled line 472)
- `moveModToIndex(ArrayList<String> mods, String modId, int index)` (decompiled line 482)
- `loadMods(ArrayList<String> mods)` (decompiled line 494)
- `ModCtx(String modId, Path jarPath, String hash, SteamWorkshop.WorkshopItemID workshopItemId, SteamWorkshop.ItemDetails workshopDetails, SteamWorkshop.BanInfo banInfo, boolean steamBanned, ZBSVerifier.CheckResult zbsResult)` (decompiled line 495)
- `checkShiftKey()` (decompiled line 744)
- `printModList(ArrayList<JavaModInfo> jModInfos)` (decompiled line 759)
- `loadJar(Path jarPath, String packageName, String approvedHash, Phase phase)` (decompiled line 771)
- `ApplyPatchesFromPackage(String packageName, ClassLoader modLoader, Phase phase)` (decompiled line 786)
- `try_call_main(Class<?> cls, Phase phase)` (decompiled line 810)
- `validatePackageInJar(Path jarPath, String packageName)` (decompiled line 838)
- `onEnterLoadMods(String activeMods)` (decompiled line 862)
- `onExitLoadMods(String activeMods)` (decompiled line 866)
- `setAutoFixModOrder(boolean value)` (decompiled line 873)
- `fixApprovalDialogCursor()` (decompiled line 883)
- `setFixApprovalDialogCursor(boolean value)` (decompiled line 887)
- `ZBSContext(Map<SteamWorkshop.WorkshopItemID, SteamWorkshop.ItemDetails> workshopDetailsById, Map<SteamWorkshop.SteamID64, KnownAuthors.AuthorEntry> knownAuthorsBySteamId)` (decompiled line 923)
- `add(String id, Path infPath, Path jarPath)` (decompiled line 932)
- `remove(String id)` (decompiled line 941)
- `getIds()` (decompiled line 949)
- `hasManifestPreload(Path jarPath)` (decompiled line 958)
- `JavaModLoadState(String id, Path jarPath, ModFlags flags, String reason, String sha256, Boolean decision)` (decompiled line 985)

## `me.zed_0xff.zombie_buddy.Logger`

- `out_msg(String msg)` (decompiled line 22)
- `err_msg(String msg)` (decompiled line 33)
- `log(int level, String message, Object ... args)` (decompiled line 44)
- `trace(String message, Object ... args)` (decompiled line 78)
- `debug(String message, Object ... args)` (decompiled line 82)
- `info(String message, Object ... args)` (decompiled line 86)
- `warn(String message, Object ... args)` (decompiled line 90)
- `error(String message, Object ... args)` (decompiled line 94)
- `formatArg(Object o)` (decompiled line 98)
- `formatArgs(Object[] args)` (decompiled line 116)
- `formatArgs(Object[] args, int fromIndex)` (decompiled line 120)

## `me.zed_0xff.zombie_buddy.LuaUtils`

- `LuaUtils()` (decompiled line 20)
- `addInvokersInfo(KahluaTable out, Object obj)` (decompiled line 23)
- `mapToLuaTable(Map<?, ?> map)` (decompiled line 72)

## `me.zed_0xff.zombie_buddy.ModApprovalsStore`

- `ModApprovalsStore()` (decompiled line 26)
- `jsonPath()` (decompiled line 29)
- `legacyTxtPath()` (decompiled line 33)
- `load()` (decompiled line 37)
- `save(FileData data)` (decompiled line 62)
- `equals(Object o)` (decompiled line 107)
- `hashCode()` (decompiled line 118)

## `me.zed_0xff.zombie_buddy.ModFlags`

- `ModFlags(int value)` (decompiled line 10)
- `has(int flag)` (decompiled line 22)
- `hasAll(int ... flags)` (decompiled line 26)
- `getSticky()` (decompiled line 34)
- `merge(ModFlags other)` (decompiled line 43)
- `with(int flag)` (decompiled line 47)
- `without(int flag)` (decompiled line 51)
- `toMap()` (decompiled line 55)

## `me.zed_0xff.zombie_buddy.Patch`

- `className()` (decompiled line 14)
- `methodName()` (decompiled line 16)
- `isAdvice()` (decompiled line 18)
- `warmUp()` (decompiled line 20)
- `IKnowWhatIAmDoing()` (decompiled line 22)
- `strictMatch()` (decompiled line 24)
- `value()` (decompiled line 29)
- `readOnly()` (decompiled line 50)
- `value()` (decompiled line 56)
- `readOnly()` (decompiled line 58)
- `readOnly()` (decompiled line 64)
- `readOnly()` (decompiled line 70)
- `readOnly()` (decompiled line 76)
- `onThrowable()` (decompiled line 94)
- `suppress()` (decompiled line 96)
- `skipOn()` (decompiled line 102)

## `me.zed_0xff.zombie_buddy.PatchEngine`

- `PatchEngine()` (decompiled line 50)
- `hasAnnotation(Method method, List<Class<? extends Annotation>> annTypes)` (decompiled line 53)
- `findMethodWithAnnotation(Class<?> clazz, Class<? extends Annotation> annType)` (decompiled line 61)
- `hasParameterAnnotation(Method method, Class<? extends Annotation> annType)` (decompiled line 69)
- `inferSignatureFromMethod(Method patchMethod, Set<Class<? extends Annotation>> specialAnnotationTypes)` (decompiled line 83)
- `applyPatches(String packageName, ClassLoader modLoader)` (decompiled line 125)
- `onTransformation(TypeDescription td, ClassLoader cl, JavaModule jm, boolean loaded, DynamicType dt)` (decompiled line 193)
- `onError(String typeName, ClassLoader cl, JavaModule jm, boolean loaded, Throwable throwable)` (decompiled line 198)
- `onIgnored(TypeDescription td, ClassLoader cl, JavaModule jm, boolean loaded)` (decompiled line 204)
- `matches(MethodDescription target)` (decompiled line 392)
- `collectPatches(String packageName, ClassLoader modLoader)` (decompiled line 505)
- `PatchTarget(String className, String methodName)` (decompiled line 560)

## `me.zed_0xff.zombie_buddy.PatchTransformer`

- `PatchTransformer()` (decompiled line 36)
- `transformPatchClass(Class<?> patchClass, Instrumentation instrumentation, int verbosity, boolean isMethodDelegation)` (decompiled line 39)
- `visitMethod(int access, String name, String descriptor, String signature, String[] exceptions)` (decompiled line 96)
- `visitAnnotation(String descriptor, boolean visible)` (decompiled line 103)
- `visit(String name, Object value)` (decompiled line 113)
- `visitParameterAnnotation(int parameter, String descriptor, boolean visible)` (decompiled line 130)
- `rewriteAnnotationDescriptor(String descriptor, boolean isMethodDelegation)` (decompiled line 170)

## `me.zed_0xff.zombie_buddy.SelfUpdater`

- `SelfUpdater()` (decompiled line 27)
- `getNewVersion()` (decompiled line 30)
- `getExclusionReasonSuffix(Path jarPath)` (decompiled line 34)
- `performUpdate(Path currentJarPath, Path newJarPath, String newVersion)` (decompiled line 55)
- `checkAndUpdateIfNewer(Path jarPath, Path currentJarPath, String currentVersion, int verbosity)` (decompiled line 91)
- `verifyJarAndGetCerts(Path jarPath)` (decompiled line 119)
- `getJarManifest(Path jarPath)` (decompiled line 151)
- `getCertFingerprint(X509Certificate cert, int certNumber, int verbosity)` (decompiled line 179)

## `me.zed_0xff.zombie_buddy.SteamWorkshop`

- `authorProfileUrl(SteamID64 steamId)` (decompiled line 32)
- `authorWorkshopUrl(SteamID64 steamId)` (decompiled line 36)
- `workshopItemUrl(WorkshopItemID workshopItemId)` (decompiled line 40)
- `SteamWorkshop()` (decompiled line 44)
- `fetchItemDetails(Set<WorkshopItemID> workshopIds)` (decompiled line 47)
- `fetchChunk(List<WorkshopItemID> chunk, Map<WorkshopItemID, ItemDetails> out)` (decompiled line 71)
- `setUnknownDetails(Map<WorkshopItemID, ItemDetails> out, Set<WorkshopItemID> workshopIds, String reason)` (decompiled line 116)
- `parsePublishedFileId(JsonElement idJson)` (decompiled line 123)
- `parseCreatorSteamId64(JsonElement item)` (decompiled line 150)
- `getUploaderID(WorkshopItemID workshopItemId, Map<WorkshopItemID, ItemDetails> byId)` (decompiled line 172)
- `idToString(WorkshopItemID wid)` (decompiled line 180)
- `SteamID64(long value)` (decompiled line 184)
- `toString()` (decompiled line 190)
- `WorkshopItemID(long value)` (decompiled line 195)
- `ItemDetails(BanInfo ban, SteamID64 creatorSteamId64)` (decompiled line 198)
- `BanInfo(Boolean status, String reason)` (decompiled line 201)

## `me.zed_0xff.zombie_buddy.SyntaxSugar`

- `typeMatcher(String name)` (decompiled line 12)
- `methodMatcher(String name)` (decompiled line 19)
- `matcherImpl(String name)` (decompiled line 29)
- `methodMatcherImpl(String name)` (decompiled line 45)

## `me.zed_0xff.zombie_buddy.Utils`

- `Utils()` (decompiled line 34)
- `firstNonNull(Supplier<T> ... suppliers)` (decompiled line 37)
- `getCacheDir()` (decompiled line 46)
- `getCachePath()` (decompiled line 53)
- `isSameFile(Path p1, Path p2)` (decompiled line 61)
- `isClient()` (decompiled line 74)
- `isServer()` (decompiled line 78)
- `isMac()` (decompiled line 82)
- `isHiRes()` (decompiled line 86)
- `isBlank(String str)` (decompiled line 90)
- `isBlank(Path path)` (decompiled line 94)
- `isBlank(Collection<?> collection)` (decompiled line 98)
- `isBlank(Map<?, ?> map)` (decompiled line 102)
- `compareVersions(String v1, String v2)` (decompiled line 106)
- `compareVersionsForUpdate(String v1, String v2)` (decompiled line 136)
- `parseVersion(String version)` (decompiled line 152)
- `comparePrerelease(String p1, String p2)` (decompiled line 158)
- `parsePrerelease(String prerelease)` (decompiled line 178)
- `prereleaseRank(String name)` (decompiled line 189)
- `isVersionNewer(String version1, String version2)` (decompiled line 199)
- `bytesToHex(byte[] bytes, String fmt, String sep)` (decompiled line 203)
- `writeFileAtomic(Path target, String content, Charset charset)` (decompiled line 217)
- `sha256(byte[] data)` (decompiled line 238)
- `sha256Hex(byte[] data)` (decompiled line 251)
- `sha256Hex(Path path)` (decompiled line 256)
- `getCurrentJarPath()` (decompiled line 295)
- `getZombieBuddyJarPath()` (decompiled line 311)
- `ParsedVersion(String core, String prerelease)` (decompiled line 329)
- `ParsedPrerelease(String name, int rank, int number)` (decompiled line 332)

## `me.zed_0xff.zombie_buddy.WatchesAPI`

- `onMethodEntered(String origin, Object[] args)` (decompiled line 43)
- `onMethodExited(String origin, Object[] args, Object returnValue)` (decompiled line 56)
- `logCall(String origin, String className, String methodName, Object[] args, int hookType, Object returnValue, boolean showArgs)` (decompiled line 70)
- `formatStack()` (decompiled line 97)
- `parseClassName(String origin)` (decompiled line 122)
- `parseMethodName(String origin)` (decompiled line 140)
- `isVoidReturn(String origin)` (decompiled line 160)
- `key(String className, String methodName)` (decompiled line 169)
- `getWatchedMethodsForClass(String className)` (decompiled line 173)
- `hasWatchesForClass(String className)` (decompiled line 183)
- `ensureTransformer()` (decompiled line 190)
- `createTransformer()` (decompiled line 212)
- `transform(ClassLoader loader, String className, Class<?> classBeingRedefined, ProtectionDomain protectionDomain, byte[] classfileBuffer)` (decompiled line 216)
- `init()` (decompiled line 254)
- `syncToWatchesTable(KahluaTable watches)` (decompiled line 277)
- `normalizeClassName(String className)` (decompiled line 309)
- `add(String className, String methodName)` (decompiled line 313)
- `add(String className, String methodName, int hookType)` (decompiled line 317)
- `checkClassAndMethodExists(String className, String methodName)` (decompiled line 342)
- `setStackDepth(int depth)` (decompiled line 353)
- `remove(String className, String methodName)` (decompiled line 357)
- `clear()` (decompiled line 370)
- `getWatchesTable()` (decompiled line 376)
- `retransform(String className)` (decompiled line 391)
- `enter(@Advice.Origin String origin, @Advice.AllArguments Object[] args)` (decompiled line 414)
- `exit(@Advice.Origin String origin, @Advice.AllArguments Object[] args, @Advice.Return Object returnValue)` (decompiled line 419)

## `me.zed_0xff.zombie_buddy.Watermark`

- `Watermark()` (decompiled line 53)
- `setMidLine(String text)` (decompiled line 56)
- `setAlpha(float alpha)` (decompiled line 60)
- `maybeDraw()` (decompiled line 64)
- `getCurrentAlpha()` (decompiled line 76)
- `isEnabled()` (decompiled line 84)
- `draw()` (decompiled line 88)
- `drawActiveJavaMods(UIFont font, TextManager textMgr, int textX, int textY, int lineH)` (decompiled line 121)
- `drawSegments(UIFont font, TextManager textMgr, int x, int y, ArrayList<TextSegment> segments)` (decompiled line 153)
- `drawGreen(UIFont font, TextManager textMgr, int x, int y, String text)` (decompiled line 162)
- `drawYellow(UIFont font, TextManager textMgr, int x, int y, String text)` (decompiled line 166)
- `loadIcon()` (decompiled line 175)
- `green(String text)` (decompiled line 220)
- `yellow(String text)` (decompiled line 224)

## `me.zed_0xff.zombie_buddy.ZBGson`

- `write(JsonWriter out, Path value)` (decompiled line 23)
- `read(JsonReader in)` (decompiled line 32)
- `write(JsonWriter out, ModFlags value)` (decompiled line 44)
- `read(JsonReader in)` (decompiled line 53)
- `write(JsonWriter out, SteamWorkshop.WorkshopItemID value)` (decompiled line 64)
- `read(JsonReader in)` (decompiled line 73)
- `write(JsonWriter out, SteamWorkshop.SteamID64 value)` (decompiled line 84)
- `read(JsonReader in)` (decompiled line 93)
- `ZBGson()` (decompiled line 103)

## `me.zed_0xff.zombie_buddy.ZBSVerifier`

- `ZBSVerifier()` (decompiled line 39)
- `check(Path jarPath, String jarHash, SteamWorkshop.WorkshopItemID workshopItemId, boolean steamModeEnabled, boolean allowUnsignedMods, Map<SteamWorkshop.WorkshopItemID, SteamWorkshop.ItemDetails> workshopDetailsById)` (decompiled line 42)
- `check(Path jarPath, String jarHash, SteamWorkshop.WorkshopItemID workshopItemId, boolean steamModeEnabled, boolean allowUnsignedMods, Map<SteamWorkshop.WorkshopItemID, SteamWorkshop.ItemDetails> workshopDetailsById, Map<SteamWorkshop.SteamID64, KnownAuthors.AuthorEntry> knownAuthors)` (decompiled line 46)
- `noticeForUi(Verification zbs)` (decompiled line 62)
- `verify(Path jarPath, Path zbsPath, String jarSha256Hex)` (decompiled line 78)
- `verify(Path jarPath, Path zbsPath, String jarSha256Hex, SteamWorkshop.SteamID64 uploaderID)` (decompiled line 82)
- `verify(Path jarPath, Path zbsPath, String jarSha256Hex, SteamWorkshop.SteamID64 uploaderID, Map<SteamWorkshop.SteamID64, KnownAuthors.AuthorEntry> knownAuthors)` (decompiled line 86)
- `knownJavaModZBSHexes(SteamWorkshop.SteamID64 sid, Map<SteamWorkshop.SteamID64, KnownAuthors.AuthorEntry> knownAuthors)` (decompiled line 146)
- `fetchJavaModZBSHexesFromSteam(SteamWorkshop.SteamID64 sid)` (decompiled line 162)
- `parseZBS(Path zbsPath)` (decompiled line 186)
- `hexToBytes(String hex)` (decompiled line 221)
- `CheckResult(ModFlags flags, SteamWorkshop.SteamID64 sid, SteamWorkshop.SteamID64 uploaderID, String notice, String blockReason, Verification verification)` (decompiled line 239)
- `unsignedAllowed(SteamWorkshop.SteamID64 uploaderID)` (decompiled line 242)
- `missingNotAllowed(SteamWorkshop.SteamID64 uploaderID)` (decompiled line 246)

## `me.zed_0xff.zombie_buddy.ZombieBuddy`

- `loadVersionInfo()` (decompiled line 28)
- `getVersion()` (decompiled line 41)
- `getFullVersionString()` (decompiled line 45)
- `setAutoFixModOrder(boolean value)` (decompiled line 49)
- `getActiveJavaMods()` (decompiled line 53)
- `getClosureFilename(Object obj)` (decompiled line 65)
- `getClosureInfo(Object obj)` (decompiled line 76)
- `getCallableInfo(Object obj)` (decompiled line 109)

## `me.zed_0xff.zombie_buddy.frontend.ConsoleModApprovalFrontend`

- `approvePendingMods(List<JarBatchApprovalProtocol.Entry> pending)` (decompiled line 24)
- `readYesNo(String prompt)` (decompiled line 58)
- `formatDate(Date date)` (decompiled line 85)

## `me.zed_0xff.zombie_buddy.frontend.ImguiApprovalDialog`

- `ImguiApprovalDialog(List<JarBatchApprovalProtocol.Entry> entries, AtomicReference<List<JarBatchApprovalProtocol.Entry>> result)` (decompiled line 84)
- `isOpen()` (decompiled line 111)
- `close()` (decompiled line 115)
- `draw()` (decompiled line 119)
- `drawBottomActions()` (decompiled line 149)
- `drawWindowIconOverlay()` (decompiled line 200)
- `drawHeaderRow()` (decompiled line 219)
- `drawHeaderCell(int columnIndex, String label)` (decompiled line 231)
- `centeredText(String text)` (decompiled line 235)
- `centeredDisabledText(String text)` (decompiled line 240)
- `centeredTextColored(int color, String text)` (decompiled line 245)
- `centeredTextColored(float r, float g, float b, float a, String text)` (decompiled line 250)
- `cellTextWrapped(String text)` (decompiled line 255)
- `cellCenteredText(String text)` (decompiled line 260)
- `cellCenteredDisabledText(String text)` (decompiled line 265)
- `cellCenteredTextColored(int color, String text)` (decompiled line 270)
- `cellCenteredTextColored(float r, float g, float b, float a, String text)` (decompiled line 275)
- `centerNextItem(float itemW)` (decompiled line 280)
- `centerNextItemVertically(float itemH)` (decompiled line 285)
- `tableCell(int columnIndex, Runnable draw)` (decompiled line 289)
- `contentColumnWidth(float contentW)` (decompiled line 294)
- `scaled(float value)` (decompiled line 298)
- `dialogWidth()` (decompiled line 302)
- `dialogHeight()` (decompiled line 306)
- `setupTableColumns()` (decompiled line 310)
- `setupFixedColumn(String label, float contentW)` (decompiled line 319)
- `columnContentWidth(String header, EntryText text)` (decompiled line 323)
- `authorText(JarBatchApprovalProtocol.Entry e)` (decompiled line 331)
- `updatedText(JarBatchApprovalProtocol.Entry e)` (decompiled line 344)
- `steamBanColumnContentWidth()` (decompiled line 348)
- `allowColumnContentWidth()` (decompiled line 352)
- `rowHeight(JarBatchApprovalProtocol.Entry e)` (decompiled line 358)
- `modCellHeight(JarBatchApprovalProtocol.Entry e)` (decompiled line 362)
- `denyAll(List<JarBatchApprovalProtocol.Entry> pending)` (decompiled line 370)
- `drawRow(int index, JarBatchApprovalProtocol.Entry e)` (decompiled line 380)
- `drawMod(JarBatchApprovalProtocol.Entry e)` (decompiled line 400)
- `drawModTitle(JarBatchApprovalProtocol.Entry e, String tooltip, boolean centerInCell)` (decompiled line 411)
- `drawPreloadNotice(JarBatchApprovalProtocol.Entry e)` (decompiled line 431)
- `drawAuthor(JarBatchApprovalProtocol.Entry e)` (decompiled line 446)
- `drawSteamBan(JarBatchApprovalProtocol.Entry e)` (decompiled line 466)
- `drawAllow(int index)` (decompiled line 477)
- `drawTrustAuthor(int index, JarBatchApprovalProtocol.Entry e)` (decompiled line 492)
- `drawAllowCheckboxes(int index, boolean interactive)` (decompiled line 517)
- `clickableButton(String label, float w, float h)` (decompiled line 537)
- `clickableCheckbox(String label, ImBoolean value)` (decompiled line 543)
- `clickableCheckboxValue(String label, boolean checked, String tooltip)` (decompiled line 549)
- `clickableCheckboxValue(String label, boolean checked, String tooltip, int checkMarkColor)` (decompiled line 556)
- `clickableCrossCheckbox(String label, boolean checked, String tooltip)` (decompiled line 574)
- `renderCrossMark(ImDrawList drawList, float x, float y, int color, float size)` (decompiled line 599)
- `loadWatermarkIcon()` (decompiled line 611)
- `loadIconTexture(String resourceName)` (decompiled line 626)
- `openResource(String resourceName)` (decompiled line 660)
- `handCursorIfHovered()` (decompiled line 669)
- `linkTextWrapped(String text, String url)` (decompiled line 675)
- `linkTextWrapped(String text, String url, String tooltip)` (decompiled line 679)
- `drawLinkTextWrapped(String text, String url, String tooltip)` (decompiled line 684)
- `centeredLinkText(String text, String url)` (decompiled line 695)
- `handleLinkInteraction(String url)` (decompiled line 701)
- `handleLinkInteraction(String url, String tooltip)` (decompiled line 705)
- `showTooltipIfHovered(String text)` (decompiled line 716)
- `showTooltipIfItemRectHovered(String text)` (decompiled line 722)
- `modTooltip(JarBatchApprovalProtocol.Entry e)` (decompiled line 731)
- `appendTooltipLine(StringBuilder sb, String label, String value)` (decompiled line 742)
- `applyTrustAuthor(int sourceIndex, boolean selected)` (decompiled line 752)
- `setAllowForTrust(int index, boolean selected)` (decompiled line 765)
- `buildLines()` (decompiled line 773)
- `initialAllow(JarBatchApprovalProtocol.Entry e)` (decompiled line 789)
- `forceDeny(JarBatchApprovalProtocol.Entry e)` (decompiled line 796)
- `canTrustAuthor(JarBatchApprovalProtocol.Entry e)` (decompiled line 800)
- `trustAuthorDisabledTooltip(JarBatchApprovalProtocol.Entry e)` (decompiled line 807)
- `formatDate(Date date)` (decompiled line 826)
- `displayName(JarBatchApprovalProtocol.Entry e)` (decompiled line 833)
- `apply(JarBatchApprovalProtocol.Entry var1)` (decompiled line 850)

## `me.zed_0xff.zombie_buddy.frontend.ImguiApprovalMain`

- `ImguiApprovalMain()` (decompiled line 50)
- `main(String[] args)` (decompiled line 53)
- `runDialog(List<JarBatchApprovalProtocol.Entry> entries)` (decompiled line 84)
- `renderFrame(ImGuiImplGl3 gl3, StandaloneIo standaloneIo, ImguiApprovalDialog dialog)` (decompiled line 175)
- `configureImguiStyle()` (decompiled line 195)
- `fontSize()` (decompiled line 209)
- `initCursors()` (decompiled line 242)
- `addScroll(double xOffset, double yOffset)` (decompiled line 247)
- `update()` (decompiled line 252)
- `updateCursor()` (decompiled line 274)
- `destroyCursors()` (decompiled line 283)
- `fbWidth()` (decompiled line 294)
- `fbHeight()` (decompiled line 298)

## `me.zed_0xff.zombie_buddy.frontend.ImguiModApprovalFrontend`

- `snapFontSize(float raw)` (decompiled line 40)
- `approvePendingMods(List<JarBatchApprovalProtocol.Entry> pending)` (decompiled line 49)
- `createImguiContext(long windowHandle)` (decompiled line 76)
- `closeImguiContext(OwnedImguiContext imgui)` (decompiled line 82)
- `pumpImguiLoadingFrame(OwnedImguiContext imgui, ImguiApprovalDialog dialog)` (decompiled line 88)
- `render(ImguiApprovalDialog dialog)` (decompiled line 130)
- `updateCursor()` (decompiled line 149)
- `updateIo()` (decompiled line 158)
- `configureImguiStyle(long windowHandle)` (decompiled line 179)
- `framebufferScale(long windowHandle)` (decompiled line 197)
- `close()` (decompiled line 211)

## `me.zed_0xff.zombie_buddy.frontend.LogOverlay`

- `enable()` (decompiled line 50)
- `disable()` (decompiled line 54)
- `isEnabled()` (decompiled line 58)
- `toggle()` (decompiled line 62)
- `addFilter(String filter)` (decompiled line 66)
- `removeFilter(String filter)` (decompiled line 70)
- `clearFilters()` (decompiled line 74)
- `checkOsdToggle()` (decompiled line 78)
- `hasVisibleLines()` (decompiled line 103)
- `refreshTimestamps()` (decompiled line 112)
- `addLine(String text)` (decompiled line 124)
- `clear()` (decompiled line 158)
- `draw()` (decompiled line 162)
- `Line(String text, long timestamp, int count)` (decompiled line 231)

## `me.zed_0xff.zombie_buddy.frontend.ModApprovalFrontend`

- `approvePendingMods(List<JarBatchApprovalProtocol.Entry> var1)` (decompiled line 10)

## `me.zed_0xff.zombie_buddy.frontend.ModApprovalFrontends`

- `ModApprovalFrontends()` (decompiled line 27)
- `resolve(String value)` (decompiled line 30)
- `resolveAuto()` (decompiled line 64)
- `lwjglxDisplayIsCreated()` (decompiled line 74)
- `imguiAvailable()` (decompiled line 88)
- `lwjglxDisplayWindowReady()` (decompiled line 98)
- `gameServerDedicatedFlag()` (decompiled line 116)

## `me.zed_0xff.zombie_buddy.frontend.SwingApprovalMain`

- `SwingApprovalMain()` (decompiled line 75)
- `main(String[] args)` (decompiled line 78)
- `modTitle(JarBatchApprovalProtocol.Entry e)` (decompiled line 107)
- `showDialog(List<JarBatchApprovalProtocol.Entry> entries, Path resp, Map<SteamWorkshop.SteamID64, String> steamIdToDisplayName)` (decompiled line 115)
- `windowClosing(WindowEvent e)` (decompiled line 128)
- `mouseClicked(MouseEvent ev)` (decompiled line 212)
- `mouseClicked(MouseEvent ev)` (decompiled line 242)
- `applyRowBackground(JComponent component, Color rowBg)` (decompiled line 439)
- `formatDate(Date date)` (decompiled line 446)
- `shouldShowTrustColumn(List<JarBatchApprovalProtocol.Entry> entries, Set<String> authorsWithBannedMods)` (decompiled line 453)
- `setAllowStateForTrustRow(int row, boolean trustSelected, boolean[] initialAllowYes, boolean[] forceDisableAllow, JRadioButton[] allowYes, JRadioButton[] allowNo)` (decompiled line 461)
- `openUri(String url)` (decompiled line 483)
- `escapeHtml(String s)` (decompiled line 494)

## `me.zed_0xff.zombie_buddy.frontend.SwingModApprovalFrontend`

- `approvePendingMods(List<JarBatchApprovalProtocol.Entry> pending)` (decompiled line 14)
- `runSwingSubprocessBatch(List<JarBatchApprovalProtocol.Entry> pending)` (decompiled line 29)

## `me.zed_0xff.zombie_buddy.frontend.TinyfdModApprovalFrontend`

- `approvePendingMods(List<JarBatchApprovalProtocol.Entry> pending)` (decompiled line 28)
- `promptForEntry(JarBatchApprovalProtocol.Entry e)` (decompiled line 40)
- `zbsStatus(JarBatchApprovalProtocol.Entry e)` (decompiled line 59)
- `formatDate(Date date)` (decompiled line 69)
- `tinyfdYesNo(String msg)` (decompiled line 76)

## `me.zed_0xff.zombie_buddy.patches.Patch_Core`

- `enter()` (decompiled line 17)

## `me.zed_0xff.zombie_buddy.patches.Patch_Display`

- `exit()` (decompiled line 14)

## `me.zed_0xff.zombie_buddy.patches.Patch_Exposer`

- `exit()` (decompiled line 18)

## `me.zed_0xff.zombie_buddy.patches.Patch_GameLoadingState`

- `setSuppressSandboxLog(boolean value)` (decompiled line 14)
- `enter()` (decompiled line 21)
- `enter()` (decompiled line 29)
- `exit()` (decompiled line 34)

## `me.zed_0xff.zombie_buddy.patches.Patch_GameServer`

- `enter()` (decompiled line 12)

## `me.zed_0xff.zombie_buddy.patches.Patch_GameWindow`

- `exit(String text)` (decompiled line 15)
- `exit()` (decompiled line 23)

## `me.zed_0xff.zombie_buddy.patches.Patch_ZomboidFileSystem`

- `exit(String str, List<String> list)` (decompiled line 29)
- `append_subdir_41(String str, List<String> list)` (decompiled line 38)
- `accept(Path path)` (decompiled line 42)
- `enter(ArrayList<String> mods, @Patch.Local(value="t0")` (decompiled line 72)
- `exit(ArrayList<String> mods, @Patch.Local(value="t0")` (decompiled line 84)
- `enter(String activeMods)` (decompiled line 95)
- `exit(String activeMods)` (decompiled line 100)

## `me.zed_0xff.zombie_buddy.patches.experimental.ExpUtils`

- `ExpUtils()` (decompiled line 9)
- `getConsoleLogPath()` (decompiled line 12)

## `me.zed_0xff.zombie_buddy.patches.experimental.Fix_ZFS_getRelativeFile_symlinks`

- `fixResult(URI root, String path, String result)` (decompiled line 17)
- `scanSymlinks(File dir, int depth)` (decompiled line 51)
- `scanSymlinksRecursive(File dir, Path rootPath, Map<String, String> result, int depth)` (decompiled line 57)
- `exit(URI root, String path, @Patch.Return(readOnly=false)` (decompiled line 85)

## `me.zed_0xff.zombie_buddy.patches.experimental.HttpServer`

- `ensureDebugOwnerThreadCache()` (decompiled line 51)
- `maybeRunLuaTasks()` (decompiled line 77)
- `runLuaTasks()` (decompiled line 84)
- `isOnLuaThread()` (decompiled line 91)
- `runOnLuaThread(Runnable task)` (decompiled line 107)
- `HttpServer(int port, boolean isRandomPort)` (decompiled line 119)
- `HttpServer(String host, int port, boolean isRandomPort)` (decompiled line 123)
- `start()` (decompiled line 129)
- `getPort()` (decompiled line 143)
- `wasRandomPort()` (decompiled line 147)
- `getInstance()` (decompiled line 151)
- `stop()` (decompiled line 155)
- `sendResponse(HttpExchange exchange, int statusCode, String response)` (decompiled line 162)
- `sendJsonResponse(HttpExchange exchange, int statusCode, String response)` (decompiled line 166)
- `sendResponse(HttpExchange exchange, int statusCode, String response, String contentType)` (decompiled line 170)
- `logRequest(HttpExchange exchange)` (decompiled line 179)
- `parseIntParam(String query, String name, int defaultValue)` (decompiled line 187)
- `parseStringParam(String query, String name, String defaultValue)` (decompiled line 204)
- `parseBoolParam(String query, String name, boolean defaultValue)` (decompiled line 221)
- `sanitizeErrorGlobalName(String name)` (decompiled line 235)
- `parseErrorGlobalNames(HttpExchange exchange)` (decompiled line 242)
- `extractErrorsFromList(int errorListSizeBefore)` (decompiled line 259)
- `parseMultipartLua(String body, String defaultChunkName)` (decompiled line 271)
- `execute()` (decompiled line 312)
- `await(long timeout, TimeUnit unit)` (decompiled line 321)

## `me.zed_0xff.zombie_buddy.patches.experimental.JavaStateDumper`

- `init()` (decompiled line 24)
- `handleSignal(Signal signal)` (decompiled line 32)
- `installKeyCallback()` (decompiled line 40)
- `handleKey(long window, int key, int scancode, int action, int mods)` (decompiled line 58)
- `dumpThreadStacks()` (decompiled line 67)

## `me.zed_0xff.zombie_buddy.patches.experimental.LuaJson`

- `toJson(Object luaValue)` (decompiled line 31)
- `toJson(Object luaValue, int maxDepth)` (decompiled line 35)
- `toJsonTree(Object luaValue)` (decompiled line 40)
- `toJsonTree(Object luaValue, int maxDepth)` (decompiled line 44)
- `toJsonValue(Object value, int depth, int maxDepth, Set<Object> seen)` (decompiled line 49)
- `isArray(KahluaTable table)` (decompiled line 125)
- `serializeJavaException(Throwable ex)` (decompiled line 138)
- `serializeKahluaException(KahluaException ex, String[] kahluaErrors)` (decompiled line 168)
- `serializeLuaReturn(LuaReturn luaReturn, String[] kahluaErrors)` (decompiled line 175)
- `stringArrayToJsonArray(String[] kahluaErrors)` (decompiled line 191)

## `me.zed_0xff.zombie_buddy.patches.experimental.Patch_DebugLog`

- `exit()` (decompiled line 14)

## `me.zed_0xff.zombie_buddy.patches.experimental.Patch_Display_title`

- `enter(@Patch.Argument(value=0, readOnly=false)` (decompiled line 14)

## `me.zed_0xff.zombie_buddy.patches.experimental.Patch_IngameState`

- `enter()` (decompiled line 12)

## `me.zed_0xff.zombie_buddy.patches.experimental.Patch_InventoryItem`

- `exit(@Patch.This Object self, @Patch.Return(readOnly=false)` (decompiled line 15)

## `me.zed_0xff.zombie_buddy.patches.experimental.Patch_KahluaThread`

- `enter(@Patch.Argument(value=0, readOnly=false)` (decompiled line 35)
- `nilCalleeDetailAfterCall()` (decompiled line 47)
- `rk(LuaCallFrame cf, Prototype p, int index)` (decompiled line 106)
- `formatConst(Object o)` (decompiled line 118)
- `enter(Object table, Object key)` (decompiled line 130)
- `exit(Object table, Object key, @Patch.Return(readOnly=false)` (decompiled line 135)

## `me.zed_0xff.zombie_buddy.patches.experimental.Patch_LuaEventManager`

- `enter(String eventName)` (decompiled line 16)
- `enter(@Patch.AllArguments Object[] args)` (decompiled line 24)

## `me.zed_0xff.zombie_buddy.patches.experimental.Patch_LuaManager`

- `enter(String filename, @Patch.Local(value="t0")` (decompiled line 20)
- `exit(String filename, @Patch.Local(value="t0")` (decompiled line 25)
- `enter(String sub, @Patch.Local(value="t0")` (decompiled line 36)
- `exit(String sub, @Patch.Local(value="t0")` (decompiled line 42)
- `enter()` (decompiled line 53)
- `exit()` (decompiled line 58)

## `me.zed_0xff.zombie_buddy.patches.experimental.Patch_MacOSRetina`

- `isPatchNeeded()` (decompiled line 21)
- `getFramebufferWidth()` (decompiled line 28)
- `getFramebufferHeight()` (decompiled line 37)
- `enter(@Patch.Argument(value=0, readOnly=false)` (decompiled line 49)
- `exit(@Patch.Return(readOnly=false)` (decompiled line 64)
- `exit(@Patch.Return(readOnly=false)` (decompiled line 78)
- `exit(@Patch.Return(readOnly=false)` (decompiled line 89)
- `enter(int width, int height, long title, long monitor, long share)` (decompiled line 100)

## `me.zed_0xff.zombie_buddy.patches.experimental.Patch_PacketsCache`

- `exit(@Patch.Return Object obj)` (decompiled line 18)

## `me.zed_0xff.zombie_buddy.patches.experimental.Patch_ServerMap`

- `enter()` (decompiled line 12)

## `me.zed_0xff.zombie_buddy.patches.experimental.Patch_UIManager`

- `enter()` (decompiled line 12)

## `me.zed_0xff.zombie_buddy.patches.experimental.Patch_hide_dirs`

- `enter(@Patch.Argument(value=0)` (decompiled line 17)
- `enter(@Patch.Argument(value=0)` (decompiled line 29)
- `enter(@Patch.Argument(value=0)` (decompiled line 41)
- `enter(@Patch.Argument(value=0)` (decompiled line 53)
- `enter(@Patch.Argument(value=0)` (decompiled line 65)
- `enter(@Patch.Argument(value=0)` (decompiled line 77)
- `enter(@Patch.Argument(value=0)` (decompiled line 89)

## `me.zed_0xff.zombie_buddy.patches.experimental.Patch_log_overlay`

- `enter(byte[] buf, int off, int len)` (decompiled line 14)
- `enter(String str)` (decompiled line 25)
- `enter(Object obj)` (decompiled line 33)
- `exit()` (decompiled line 41)
- `exit()` (decompiled line 49)

## `me.zed_0xff.zombie_buddy.patches.experimental.PreMain`

- `premain(String[] args)` (decompiled line 18)
- `writePortFile(int port)` (decompiled line 68)

## `me.zed_0xff.zombie_buddy.patches.experimental.ZBEventLog`

- `shouldLog(String eventName)` (decompiled line 23)
- `isEnabled()` (decompiled line 33)
- `setEnabled(boolean value)` (decompiled line 37)
- `enable()` (decompiled line 41)
- `disable()` (decompiled line 45)
- `include(KahluaTable names)` (decompiled line 49)
- `include(String name)` (decompiled line 53)
- `exclude(KahluaTable names)` (decompiled line 57)
- `exclude(String name)` (decompiled line 61)
- `getIncludes()` (decompiled line 65)
- `getExcludes()` (decompiled line 69)
- `addNames(KahluaTable t, Set<String> set)` (decompiled line 73)
- `reset()` (decompiled line 88)

## `me.zed_0xff.zombie_buddy.patches.experimental.ZBPacketLog`

- `shouldLog(String simpleClassName)` (decompiled line 23)
- `isEnabled()` (decompiled line 33)
- `setEnabled(boolean value)` (decompiled line 37)
- `enable()` (decompiled line 41)
- `disable()` (decompiled line 45)
- `include(KahluaTable names)` (decompiled line 49)
- `include(String name)` (decompiled line 53)
- `exclude(KahluaTable names)` (decompiled line 57)
- `exclude(String name)` (decompiled line 61)
- `getIncludes()` (decompiled line 65)
- `getExcludes()` (decompiled line 69)
- `addNames(KahluaTable t, Set<String> set)` (decompiled line 73)
- `reset()` (decompiled line 88)

## `me.zed_0xff.zombie_buddy.patches.experimental.http.LogHandler`

- `handle(HttpExchange exchange)` (decompiled line 18)
- `tailFile(String path, int lines)` (decompiled line 31)

## `me.zed_0xff.zombie_buddy.patches.experimental.http.LuaHandler`

- `handle(HttpExchange exchange)` (decompiled line 45)

## `me.zed_0xff.zombie_buddy.patches.experimental.http.RootHandler`

- `handle(HttpExchange exchange)` (decompiled line 14)

## `me.zed_0xff.zombie_buddy.patches.experimental.http.StatusHandler`

- `handle(HttpExchange exchange)` (decompiled line 14)

## `me.zed_0xff.zombie_buddy.patches.experimental.http.VersionHandler`

- `handle(HttpExchange exchange)` (decompiled line 15)

## `me.zed_0xff.zombie_buddy.patches.experimental.zbUtils`

- `zbInspect(Object obj)` (decompiled line 43)
- `zbInspect(Object obj, Boolean bPrivate)` (decompiled line 48)
- `zbMethod(Object obj)` (decompiled line 79)
- `zbMethods(Object obj)` (decompiled line 84)
- `zbMethods(Object obj, Boolean bPrivate)` (decompiled line 89)
- `addMethodSignature(Map<String, ArrayList<String>> byName, Method m)` (decompiled line 149)
- `buildMethodSignature(Method m)` (decompiled line 162)
- `zbFields(Object obj)` (decompiled line 182)
- `zbFields(Object obj, Boolean bPrivate)` (decompiled line 187)
- `zbGet(Object obj, String name)` (decompiled line 217)
- `zbGet(Object obj, String name, Object defaultValue)` (decompiled line 222)
- `zbSet(Object obj, String name, Object value)` (decompiled line 227)
- `zbCall(Object obj, String name, Object ... args)` (decompiled line 232)
- `zbKeys(Object obj)` (decompiled line 237)
- `zbValues(Object obj)` (decompiled line 261)
- `zbMap(Object obj, String methodName)` (decompiled line 285)
- `zbMap(Object obj, LuaClosure closure)` (decompiled line 293)
- `invokeNoArgMethod(Object target, String methodName)` (decompiled line 382)
- `zbMapByMethod(Object obj, String methodName)` (decompiled line 395)
- `zbGrep(Object obj, Object patternOrPredicate)` (decompiled line 433)
- `zbGrep(Object obj, String pattern, boolean caseSensitive)` (decompiled line 448)
- `isCallable(Object o)` (decompiled line 491)
- `callPredicateTruthy(Object callable, Object ... args)` (decompiled line 495)
- `zbGrepWithPredicate(Object obj, Object predicate)` (decompiled line 509)
- `matches(String a, String pattern, boolean caseSensitive)` (decompiled line 546)
- `matches(String a, String b, String pattern, boolean caseSensitive)` (decompiled line 553)
- `zbgreplog(String substring)` (decompiled line 562)
