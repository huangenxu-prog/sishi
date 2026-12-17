# 四时 · 天候
- 和风天气 Weather v1 (current, hourly, daily), GeoAPI v2. HTTPS + X-QW-Api-Key.
- 首次点击天气小组件或日历右下角菜单“天候”，配置 API Key，定位或查找城市。
- API Key 不在源码、构建日志和 IPA 预置配置中。用户输入后保存在本地设置。
- App Group group.com.sishi.calendar 共享城市、凭据与天气缓存；正式签名需支持该组。若个人侧载签名不支持 App Group，App 可单独运行；长按天候 Widget 编辑，填写独立城市与 API Key，使用自己的缓存。若签名工具拒绝 App Group entitlement，可在签名时去掉该组权限，但需要手动配置 Widget。不要修改原日历 Widget。
- 请求按地点缓存 30 分钟，Widget 建议每小时刷新（系统最终决定），手动刷新可重新请求。无网络时保留上次成功数据并标记缓存。
- 原日历画面及小组件不改，仅新增原有折叠菜单的“天候”入口和 Widget 深度链接。天气画面复用现有画作与主题，按晴雨雪夜调整色调或叠加细节；未生成独立天气画作。
- 不调用收费的海洋、热带气旋、辐照接口。API Key 日限额可能于 2027 年发生变化。
- 官方参考：https://dev.qweather.com/docs/api/weather/ 、https://dev.qweather.com/docs/api/geoapi/city-lookup/ 、https://dev.qweather.com/docs/configuration/authentication/ 。

## Personal build without key entry
- Set repository Actions secret QWEATHER_API_KEY once, and keep the repository private for credential-bearing artifacts. The workflow generates Shared/BundledWeatherCredential.swift only in the runner. A public repository can build without a bundled credential; the workflow omits bundled credentials from public builds.
- The app and widget automatically prefer the bundled credential. Manual setup is retained for builds without a secret. App Group still governs sharing the selected city and cache; if unavailable, set a city on the widget, no key entry needed for the bundled build.
- A bundled key can be recovered from an IPA. Do not distribute personal builds publicly.

## 1.2.1 device fixes
- Constrain weather detail and weather widget art to the available viewport width; extend detail landscape through the bottom safe area. Public CI builds omit any configured secret rather than failing. Widget renders an explicit configuration or error entry and retries when no data is available. Existing credentials remain on-device. Shared container behavior remains dependent on signing.

## 1.2.3 widget recovery
- Add the default StaticConfiguration widget (SiShiWeatherLive), using the same provider lifecycle as the calendar widget; retain the old AppIntent widget as an independently configured fallback.
- Atomic shared-container settings and current snapshot files supplement shared preferences. Open Tianhou once to migrate existing settings, then add the new “四时 · 天候” widget. No new credential entry is needed if the signing permits a shared container. If the signing strips App Groups, the fallback remains available and may require its own city/key. Device testing is required.

## Private per-install weather configuration (1.2.5)
- Restore the 1.2.3 signing declarations; remove the experimental Keychain entitlement. The widget registry and the calendar widget are unchanged.
- Public CI produces a generic unsigned IPA without any credential. After downloading, a private packaging step can place SiShiPersonalWeather.plist with string APIKey and DefaultCity into both the app and widget bundle, before the user signs the IPA. Do not upload this personal IPA publicly.
- The default static widget can resolve its packaged city and fetch directly using the packaged key, without App Groups. Its independently cached location is used on subsequent refreshes. This city is a fixed initial fallback, not device geolocation. Shared settings, if legitimately available, still take precedence. The main app retains its normal location flow.
- The device must still accept the final app and widget signatures. This change does not bypass provisioning checks or establish that a particular resigning tool supports extensions.

## 1.3.0
- Preserve calendar widget kind and both existing sizes. Small Tianhou and new medium combined widget share an independent static timeline provider. Retire the redundant editable weather widget from the bundle.
- Request widget location using NSWidgetWantsLocation and isAuthorizedForWidgetUpdates, with a 4-second timeout. App must first have location authorization and user must allow widget location. Fallback uses last independently resolved location or packaged default, explicitly labeled. No additional signing entitlements or shared credential requirement.
- Keep the successful 1.2.5 personal plist injection and existing bundle identifiers. Device location behavior and visuals require physical device acceptance.

## 1.3.1
- User reports the medium combined widget works but the small standalone widget does not even after removal/re-add. Root cause of runtime failure is not established. Retire the old standalone kind and use the working SiShiWeatherCombined kind for both sizes, selecting layout by widgetFamily. Preserve the existing calendar registration and combined medium rendering. Small weather layout explicitly renders fallback text rather than a redacted skeleton. Existing small weather widgets must be replaced once; add the small size of 四时 · 天候. No signing, credential, location or API changes.
