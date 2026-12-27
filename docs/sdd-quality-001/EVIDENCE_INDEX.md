# 證據目錄 ｜ SDD-QUALITY-001

大檔在 Owner 的本機交付目錄 `Quality-20261219-7af9c4e/`，本頁使用相對交付路徑。沒有上載遊戲進度、瀏覽器資料或本機私有路徑。截圖來自實際 Godot WebGL 遊戲。除註明為測試情境者外，路線用可用輸入走出。另見 [技術量度口徑](TECHNICAL_SPEC.md)。

| ID | 路徑 | 內容與限制 |
|---|---|---|
| B0 | `checkpoints/r0-source.tar.gz`、`r0/identity.txt`、`r0/web/`、`r0/web.sha256` | 原版追蹤檔快照、Git 身份及隔離可玩輸出 |
| B1 | `r0/first.log`、`r0/first/{intro,spawn,step-1,step-2,step-3,step-6,step-7,pause,turn,fall,after-fall,return}.png`、`session.webm` | WebKit 七跳、轉鏡跌街、暫停、返回。原始瀏覽器影片無音軌 |
| B2 | `r0/views.log`、`r0/views/` | 5 個畫面尺寸，日夜、起點、分支、暫停、選項及部分失物簿／五跳 |
| B3 | `r0/survey-1/stop-10.png`、`r0/survey1.log`、`r0/calibrate/`、`r0/film/` | 6.85 m 相機低位及再次失手。calibrate 用每站暫停取得安全位置，僅作操作路線驗證 |
| B4 | `r0/{route,trial-ch,film2}/data.json` 和相應 .log | 探索性控制器在貨網或音響落腳；預期登頂斷言失敗並保留。輸入參數調校過，排除於匹配比較 |
| B5 | `r0/native/`、`r0/native.log`、`r0/node.log`、`r0/footholds.log` | 隔離測試、碰撞採樣，保留損壞存檔測試原始行 |
| B6 | `r0/independent.md` | 原版評審回覆的主理人紀要，非發行批准 |
| B7 | `r0/film2/{audio.pcm,audio.json,opening.wav,sound-levels.json}` | 遊戲實際網頁混音，無咪、無系統錄音 |
| B8 | `r0/wkfilm1/`、`r0/{wk1,ch1,wk2,ch2,wk3,ch3}/`，各自 .log 和 .exit | 標準控制器實玩。每次資料為 data.json 和 summary.json，wkfilm1 是獨立錄影和逐站影格。wk 為 WebKit，ch 為 Chrome |

## R1 · 方向與選路

- `r1/red/{compass,compass-web}.log` 為原版失敗。首稿 `r1a/compass.log`、`r1a/first/step-1.png`、`r1/red/default-heading.log` 分別記錄切換岔路及木枱遮擋。曾只試轉鏡後的 `tabletop.log` 通過，加入未轉鏡的測試才成功重現。
- `r1b/{compass,first,pickup,views,duo}.log` 為修正後實際網頁。對照 `r0/first` 和 `r1b/first` 的 spawn、step-1、step-6、fall。跌落影格按回到街面事件選取，計時與移動物件相位略有不同。
- `r0/{height-grid,low-jump}.log` 為 R2 前置實體測量。相同構圖用獨立 QA 匯出放置角色，之後重力、接觸和操作沿用原版。首輪 QA 的 keys、bellows、rung、keys-night 在貼面放置時未觸發到站事件，不能用作比較。改從面上較高處放下，以 `r0/verified` 四張替代，其他取 `r0/poses`。

## R2 · 低位攀回

- `r2/low-red.log`、`low-1`、`diagnose-1…4`、`sweep-*`、`second-action-red` 和 `low-3.log` 保留 6.85 m 錯誤引導、短暫滑移、無法步行上機頂及第二跳推幅對照。第二跳向前推滿的路徑三次均過，不能由此推算體感成功率。
- `r2a/poses/` 對照原版 QA 的 7 個低高位，`r2a/recover/{shelf,rim,body,board}.png` 及同目錄 `session.webm` 為 951×585 手機版 WebKit。起點由獨立 QA 匯出指定，隨後用對準按鈕、搖桿和右拇指滑跳。記錄見 `r2a/{rec,recover}.log`。首趟腳本失敗原因見進度表。正式匯出無 QA 指令。
- `r2a/{native,node,compass}.log`，`r2a/native/low_footholds.log` 及 `r2a/tree.txt`。僅隔離原生測試使用臨時存檔。真機及實際玩家未驗。

## R3 · 驚喜、追船、分段和電纜轆

- 首次新玩法及修正記錄在 `r3/{flight-red,coins-red,meshes,flight-2,race-budget-red}.log` 及 `flight-3`、`mesh-2`、`race-budget-green`。初版未支援新提示，網格錯誤和舊秒數均留底。首輪 24 跳見 `r3a/journey2`，第 10 站失手見 `r3a/journey`。對照 `r3a/journey2/aim-2.png` 及 `r3b/journey/aim-2.png`，新避讓用可見郵章的投影範圍。
- 練習匯出使用獨立臨時資料。原始六跳、前一版航線、後續快慢兩個結局在 `r3b/{chase,chase2}`、`r3c/{chase,chase-slow}`。最後兩組附 `play.mp4`、`mux.json`。錄影聲音為同頁 Web Audio，開始時間用影像長度減最後取樣時間、加首次回報及 50 ms 錄音回調修正，屬近似同步。
- `r3/{pause-red,summit-red}.log` 和 `r3c/{pause,views,native,node,summit,summit-chrome,save-webkit,save-chromium}.log`。分段網頁及存檔用 qa3，單獨 scene 有 qa_land 等指令。沒有放進可玩匯出。測試的 1.8 秒左右成績只用來測 UI，真實遊戲結果見 `r3d/journey/summit.png`，73.60 秒。
- `r3b/journey`、`r3c/journey` 均在電纜轆失手。`r3/steel-trials.log` 第一輪含未穩位置，排除。固定 4 個穩定位置 × 11 個時長見 `steel-before`（6/44）。`steel-detail` 可看到鞋尖到達內圈直面時速度急跌。第一候選 `steel-ferrule1`（26/44）因 `reel-1` 的警告和位移撤回。原形跨步 `steel-step1` 40/44，`reel-gap-red` 捕捉到兩段成功中間有斷點。最終 `reel-gap-1` 42/44，所有原有成功時間仍然成立，`route-reel` 通過。這是特定輸入，不能當真人成功率。
- `r3/{whale-red,whale-1,whale-2,air-check,air-green,flight-4}.log`，`r3d/journey/{aim-15,whale-peak,whale-breach,aim-18,summit}.png` 及 `play.mp4`。第一輪測試誤用未解鎖練習，補上第 12 站落腳。郵章曾蓋過紙飛機重播文字，修復後同一時刻保留兩項名稱。

## R4 · 操作、物件、船票、鏡頭與重播

- Q09 的原生分步記錄在 `r4/{feedback-red,feedback-ack,feedback-pause-red,feedback-cues-red,feedback-1,feedback-verbose}.log`。前四次先後證實時序、起跳聲、停聲及事件缺漏。固定加速並不追音訊時鐘，曾出現 PASS 後殘留資源，故不接納該次。其後依現有音訊組用 60 Hz 實時上限重測。混音見 `r0/wkfilm1` 和 `r4a/journey2` 的 `events.wav`、`levels.json`、`audio.json`。另保留 `r4a/journey` 相機低面那次實玩。
- Q10 見 `r4/{prop-baseline,fittings-red,fittings-1,fittings-2,fittings-layout}.log`、`r4b/poses`。對照 `r0/poses` 及 `r0/verified`。另見 `r4b/{checkpoint,checkpoint-ch,native,node}.log`。
- Q22 見 `r4b/{ticket-red,p-ticket-red}.log`、`r4/{flight-cold-red,flight-cold-green}.log`。WebKit 及 Chrome 的 `r4c/{ticket,ticket-ch,summit,summit-ch}` 實跳及獨立短程 QA。橫直向暫停分別見 `r4c/pause`、`r4c/pause-ch.log` 及 `r4c/options-timing.log`。Chrome 一度兩欄同步為 true，已在 `r4d/{pause,pause-ch}.log` 解決。
- Q23 先以 `r4/{occlusion-before,camera-spans,stereo-red}.log` 分辨中線和鞋側，對照 `r4/{stereo-1,occlusion-1,camera-1}.log`。固定 QA 鏡位 `r4e/poses/radio.png` 和手動對準後的 `r4e/aligned/radio-aligned.png`。方向並無偷轉，只有遮擋調整俯仰。上攀提示遮倒數見同一影格及 Q24 的 `r4/{stereo-cue-red,race-cue-red,stereo-cue-1,race-cue-1}.log`。
- Q25 見 `r4/replay-red.log`、`r4d/stamp-replay-red.log`。較新的實跳船票 `r4f/{ticket,ticket-ch}/{first-ticket,stamp-clip}.png`，原有直屏解碼 `r4f/{replay,replay-ch}.log`。四段樣本及退出檢查 `r4/{harbour_whale,last_flight,highlights,airmail}-clip2.log`。即時暫停另見 Q28。Q26 實際鬆手起跳在 `r4/{release-red,release-green}.log`。

## R5 全程回歸及修正

- df8adc9 全程見 `r5/{wk1,wk2,wk3,ch1,ch2,ch3}`，另有 `r5/cold.log`。保留未到終點的試跑。獨立覆核意見摘要在 `r5/independent.md`。指標須只在同版本、完整場次間比較。
- Q27–28 的失敗見 `r5/wrap-red2.log`、`r5/instant-red.log`，通過見 `r5a/{summit,summit-ch,ticket,ticket-ch}.log`、`r4/harbour_whale-clip3.log`。Q29 先後見 `r5/keys/{baseline-1,candidate-1,candidate-2,candidate-green2}.log`、`r5/arrival-{red2,green}.log`。全程原始資料見 `r5a/{journey,postcards,postcards2}`。
- Q30 見 `r5/bollard/{baseline,candidate,aim-red2,aim-green,aim-new,align-scan,line-confirm}.log`。Q31 壓力測試原始錯誤在 `r5/bollard/line-scan.log`，隔離重現及修復在 `r5/pose/{baseline2,candidate2,detail-red,calc-rig-red,r0-rig-red,rig_integrity-green,rig-detail-green,measure-pose-green}.log`。正式 Web 的定點反覆跳在 `r5/pose/roof-base` 和 `r5b/roof-retest`。
- Q32 斜向腳掌見 `r5/bollard/rim-assert-red.log`、`r5/pose/{rim-red-info,rim-curve3,reel-test-curve3,approach-confirm}.log`。Q33 的零輸入位置見 `r5/pose/{calc-idle,contact-baseline,idle-check}.log`、`r5/bollard/{idle-red,stationary-green}.log`。角度和助跑探測是受控遊戲內試驗，不是人類成功率。整局的分別見 `r5b/{gold,postcards,journey,full}.log`，以最後的斷言／退出碼判斷，不以登頂一項代替重播驗收。
- Q34 見 `r5b/{portrait-red,gold}.log`、`r5c/portrait-{webkit,chromium}` 及 `r5c/gold/clip-*.png`。Q35、Q36 分別見 `r5b/{harbour_whale-decider-red,finish-red,harbour_whale-outcome,last_flight-outcome}.log`。第一次 `last_flight-decider-red` 是測試變數重名，修正後才得到行為失敗。R5C 正式 WebKit 全程見 `r5c/{gold,full,miss}` 及另一次限定練習 `r5c/late`，聲音在 `r5c/full/play.mp4`。四段實際匯出、早遲和方向解碼見 `r5c/decode.log`。混音首次檢查工具缺結尾標記，即使原腳本退 0 仍拒收，補上 7 個窗口的明確檢查再跑 `r5c/mix-checked.log`。Q36a 見 `r5c/{native-keys-red,margin-red,margin-late-red,keys-margin-green}.log`。

## R6–R7 飛行、快跑與追船

- Q37–38a 的首個介面失敗在 r5c/district-red.log，舊外觀重現見 r5c/district-flyby-red2.log。第一次 district-flyby-red 用了未同步副本。修正後見 r5c/district-1.log、r6/routes-*.log、r6/portrait-motion-{red,green}.log。四批 70 個同鏡畫面在 r5c、r6、r6a、r6d 各自的 folds 目錄。r6/draw.log 是檢查器未開設定，r6a/draw-facts.log 重跑通過。r6a/lens-{wk,ch}.log 驗證五個尺寸。
- Q39–40 見 r6a/pearl-{red,green}.log，r6a/{parade,gold,survey,survey2,corner-scan,corner-line,fast-rear-red,fast-rear-1,verify-corner}.log。七個三跳中最後一格改善見 r6b/facets-corner-4.log。
- Q41–42 的反例見 r6b/{parade,gold,survey,survey2,reel-side-red}.log。淘汰的凸面試驗及最終網格見 r6b/reel-facets-{1,2,3,4}.log、route-facets-4.log。r6c/profile-{red,1}.log 檢查 HUD 間距。r6c/{parade,gold,paradech}.log 包括 Chromium 跌回下層。r6d/{parade,full,gold,late,decoder,miss}.log 包含實際集章、影片解碼及兩章未滿預期的失敗。
- Q43–45 見 r6c/peg-{line,stride}.log、r6d/peg-{red,1}.log、r6d/music-red.log、r6d/flight_score-music-{1,2}.log。r7/chase-mux.log 及 r6d、r7 的 early、latefilm 目錄各含未剪接畫面和獨立聲軌。原路線在 r7/parade.log 未推盡失手，r7/hero.log 用相同按鍵按提示決定力度。
- Q46–47 見 r6d/{postage-miss-red,last_flight-corr,duo}.log，duo-step-18830-48、duo-step-18865-48 和 pad-{18867,18868}-48 的逐步輸入。r6d/cushion-red.log 為舊副本，cushion-red2 才是正確失敗；cushion-1 是解析失敗，cushion-2 才是通過。r7/native/last_flight.log、r7/{duo,duo-high,full,miss,early,latefilm,gold,late}.log 保留原測試及每個結局。r7/mail-miss* 保留不同偏角的正反例。

## R8–R8A 入口、錄音和交付演練

- Q48 的標題試驗在 r7/intro-red.log 及 intro-1.log。r8a/native/last_flight.log 覆蓋最後船位。五個新開局與實際返主頁詳見 r8a/views.log。另見 r8a/{titles,layout,duo,interruption}.log 和 r8a/{save-webkit,save-chromium}.log。只有明確的測試命令才啟用 QA 存檔及初始站，見執行記錄。
- Q46 使用 r8a/mail-miss-{webkit,chromium}.log，第三跳 -0.30 弧度；另以 0.40 弧度 WebKit 再現。每次都落穩電視，得 1/2 提示，沒有誤發獎勵。
- Q44–45 的 PCM 重算記錄 r7/mix-clock.log、視音合成核對 r7/remux.log。初版 mux-initial.json 只核對檔案時長。重新檢查串流得知原先的 raw PCM 輸入時間偏移並未在 mp4 生效。改用實際樣本靜音補位，按最後一塊音訊向前定位，包含 Chromium 啟動的排隊靜音。每段保留原始 session.webm 和 PCM。重新解碼驗證音軌起聲及完整流，詳細見 mux.json。約 50 ms 的收尾校準仍是估計，不能外推裝置延遲。
- R8A 交付試跑見 r8a/batch-release.log。保留 r8a/hero 第九跳失敗，另有完整 hero-ch、gold、full 及最後一段 early、latefilm、late。r8a/roof-retest.log、r5/pose/final-168.log、r8a/folds.log 核對角色和不同形態。最終數據另列。

## R9–R9B · 白鍵、改道與鏡頭

- Q49 問題片段為 r8a/hero。先看 r8a/arc-detail，首個 arc-0 反覆重設遊戲時鐘引發瞬間角速度，不能推出遊戲情況。以下用真正轉動的唱盤。r8a/arc-steady、arc-tune、keys-half、keys-shift-all、arc-shift-soft 記錄取捨。近位置 turn-near-red、turn-near-1（缺 PASS）、turn-near-2、3，外圈 outer-control、outer-aim、outer-red、outer-ok。最後 arc-final、outer-final、central-key-final、turn-near-final、to-top-final。均附實跑日誌。r5/independent.md 的 52ad6e7 覆核逐一檢查保留舊成功起跳。
- Q49 配對 Web 試驗 keys-old（2b3cd72）與 keys-new（52ad6e7），record 為 WebKit，chrome 為 Chromium。只在測試場景預放到黑膠，固定相同步序對準、助跑 14 步、起跳。對比 frame-19、24、39、47、59、84、125 與 trace.json。物理第 84 步舊版仍在空中並向下跌，新版到達第 9 站。對準後視角會不同。第 125 步舊版在原點高度以下，新版仍在白鍵。
- Q50 在 r8a/wrap-name-red.log 實測錄音帶拆行，r9/wrap-name.log 使用 DOM 字框並點按。r8a/first/pause.png 及 r9/first/pause.png。r9/final-checks.log、r9/native、r9/node.log 是 Q49–50 當時的回歸。
- Q51 r9/fan-return-red.log、fan-return.log、r9b/native/turntable.log。fan-old（52ad6e7）和 fan-new（366f451）的 record、ch 有腳位、選項、朝向及轉盤角度。r9b/branch-turn.log。相同腳位及轉角下按「返主線」與主動對準之差。QA 會暫停實際物理以保持角度。完整遊戲沒有這些定位或定格指令。

## R10 · 鏡頭清晰度及回歸

- Q52 r9b/bollard-red.log、bollard-shadow.log、camera-shadow.log、camera-derived.log。視線量度獨立於角色碰撞。r10/clear-web.log、clear-motion.log 及 keys-new、keys-clear 的 record、chrome。各 trace.json 在同一引擎逐位元組比較。機位在手動對準後縮短，玩家移動不變。額外視線查詢檢查也在 r10/native/camera.log。
- r10/native-attempt1 保存首次缺少精確標記的失敗。r10a/increment.txt 列明 7122d2e 與 78a38fe 只有測試腳本差異，未改匯出內容。完整重測 r10/native.log、native.exit、native/、node.log、node.exit。兩條預期解析錯誤皆在 native/recovery.log，其餘引擎錯誤不容許。
- play/web.sha256、checks.log、http.log 是從交付版目錄及本機啟動器經 HTTP 核對同一批 31 個檔案的紀錄。RUN.md 說明本機入口。TEST_SESSION.md 係空白測試表，並非已收集的玩家意見。

## R11 · 影低嗰一跳

- Q53–55。原生 r10/postcard-red.log、Web r10/postcard-red-web.log 是增加相片前的兩次預期失敗。r11/postcard-1.log 是練習未解鎖的測試前置錯誤，postcard-2 及 r11a/native/camera_postcard.log 為修正後檢查。r10/postcard-red/951-top.png 與 r11a/postcard-webkit/951-top.png 由同一低位手勢起步。r11q/postcard-webkit/390-top.png → r11a/postcard-webkit/390-top.png 為直屏裁切複查。兩張都驗前景佈局，光照不能作等條件比較。
- r11a/postcard-{webkit,chromium}/ 及同名日誌。951 × 585 用速遞員，594 × 368 用短手暴龍，390 × 844 用菠蘿油俠。各有兩個角度實際儲存的 PNG、當刻的相簿、暫停及機頂截圖。用本機測試版選定起步位置，其後用實際觸控。原生版本身及兩個瀏覽器都有測試。相片重現姿勢，角度由玩家另選，並非擷取手機鏡頭。正常發行選項下的落腳畫面另看 r11a/hero-ch/stop-10.png。
- Q56。r10/actual-corner、actual-hints、climb-webkit、climb-chromium，分辨貼框角位、必須先跳的高度和正常上頂。r11p/delay-red、camera-aim、front-*，r11q/profile-58、r11/shelf-50 及 r11a/native/ 的低位測試。r11a/prints11a.log 涵蓋網頁相片及從三個位置出發的真實手勢。測試既有踏板、跌回、滑板和每邊的導向。
- Q57。r11/context-red.log → r11a/postcard-*.log 和 r11a/record-loss-*.log。兩個瀏覽器均驗開相片後、正在錄影時中斷，包含撤銷物件連結、釋放畫布和影片軌及防止舊回呼再打開。舊方式只靠二次監聽，會被主處理器截停。測試合成可取消事件並保留復原視窗，未拔除或重設 GPU。
- Q58。r11/photo-items.log、items-red.log → r11a/items-green.log。第一次離地與最後一次推進分開檢查。由風扇真實拾取，及在白鍵、機身下層預設二段跳再使用，實際落機頂。無道具時的機頂、跳離、跌落等反例保留。獨立覆核意見見 r5/independent.md。
- Q59。r11/crosscheck.log、movie-audio.log、r11a/frameclock.log、media11a.log、movie-audio.log、audio8.log。各片段原始 session.webm、audio.pcm、audio.json、data.json、crosscheck.json、waveform.json、mux.json、play.mp4 按路線存放。WebM 為瀏覽器錄影，PCM 只收網站內的遊戲聲。用遊戲實際影格對應時間，再以起跳聲交叉核對。R11 重新封裝音軌，逐串流檢查原有 H.264 畫面不變。R11A 由原始影像首次轉碼，不存在舊 H.264，日誌「same H264 False」表示首次轉碼。最終精華在 OnlyJump.mp4，剪接點在 OnlyJump.json。九段來自同一局，無加速，切點只做短淡入和淡出防音爆。舊片的關頁時間估計曾相差逾一秒，不採用作聲畫證據。

## R12 · 紙盒至招領枱

- Q60。兩趟按正常遊戲手勢的旅程 r11a/hero.log、gold-b.log 在第 18 跳失手。第 11 跳的另一次失敗屬相機低位，分開處理。r11a/desk-window.log 記錄兩個踏上鋼樑的起步位置，前段 12 至 18 步，後段 11 至 18 步。112 次到紙盒，107 次到招領枱。失敗時的要求速度、碰撞及落腳見 desk-trace.log。desk-red.log 重現已經跳起、第一個物理步卻下降 0.2075 m。r12a/native/parcel_takeoff.log 同一路線上升 0.1049 m，含舊書籤和斜面。
- Q61。r12p 是試驗目錄，目錄內的 tree.txt 只代表最開始的 65b0c08。八面版本 r12/native.log、parcel-lip-red.log 在擦邊失敗。r12/rim-red.log 使用錯誤試驗副本，不納入。r12p/profiles.log 比較了容差和不同分割。半柱 47ac9ec 雖通過原始兩個反例，r12p/ridge-halves.log 仍有 138 組突進。r11a/ridge-baseline.log 有 159 組。保留原始診斷。初次 rim-window 的法線有誤，按修正後的 rim-slopes、rim-slopes-detail、rim-x、rim-turn 確認摺邊設計。
- Q61a 最終證據在 r12a，由 f92dec6d763b2c107e2c672a288b66a3a0bee71c 用 git archive 重新抽取。scripts/frozen12.zsh、ridge-source.py、parcel-step.gd、parcel-stress.gd、parcel-coverage.gd。r12a/ridge-check.log、ridge-source.txt、frozen12.log。398 個檔案直接比對。parcel-112.log、parcel-1458.log、parcel-1368.log 在另一目錄重跑，獨立檢查所有組別、最大步距、剖面及引導。三份日誌都與早期試驗逐位元組相同。獨立唯讀覆核見 r5/independent.md。
- Q60a。parcel-old 及 parcel-actual 各有 webkit14、webkit15、chromium14、chromium15 的逐步記錄及截圖。請勿使用測試中的 parcel-new 當成最終版本。每組 frame--1、frame-0、frame-10、frame-22、frame-58 等原圖與 trace.json 同資料夾。parcel-A/film 對 parcel-C/film-checked 各 103 張，-30 至 +72 步，固定物理步擷取，實際遊戲與輸入，非實時效能。parcel-C/film 初次核對指向被否決版本，保留失敗。最終對應 r12a/step-film.log、step-film.json、step-movie.log。Parcel.mp4 每秒 15 個動作取樣，輸出 30 fps，前後各定格 5/15 次，246 個影格，無聲。另有同一正常匯出的未定格整局。

## R13–14 · 相機低位、出相和起步

- Q62 至 Q63。r13/、r13a/ 保留錯誤提示、第一批鏡框判斷和機頂停步失敗。r13b/ 是 a5edc44。camera-old 和 camera-b 的 webkit-lens、chromium-lens、webkit-board、chromium-board 按相同步數比較 HUD、腳位及去向。第 74 步看提示，180 步看誤認機頂，140 步看跨過機頂後前往滑板。不同走位令其後構圖不同。
- r13b/native.log、node.log、frozen13b.log、ridge-check.log、story13b.log、timed63B.log、finishshort.log、prints13b.log。網頁列表按 screen13b、return13b、last13b 合併，save-chromium-interrupted 和 views-interrupted 為中斷保留。以個別日誌和 .exit 為準。
- Q64。r14/low-red.log、actual-aim-exit.log、sides-truth.log、scan-e-low、scan-e-pos、scan-e-wide、e-240。舊 R11 的出相可能仍在高鏡框。用 scripts/depth-low.py 依同一機頂深度重算，不能以原來 50 次出相及採樣數當成 50 次到頂。scripts/compare-fixed.py 列明所有轉變，包括未能保留的舊成功。
- Q65。r13b/early 和 ladder 的 data.json、audio.pcm、session.webm、play.mp4，剪接資料 LastJump.json。兩局只代表同一版的兩次操作，並非除了梯上等待之外完全相同。r15/first-arrival-sound.log 的前三段對應三個不同賽果，都匹配原 summit 音。
- Q66。r14/still-2-red、still-2-near、trace94、slant-red-probe、slant-green-probe、e-edge、e-idle。診斷腳位從原地放手到再次起跳，記錄地面、提示、動畫支撐是否存在及攝影時機。兩套外沿測量以已完成的 outer-rim07、curve-288 及 curve-132 為準，不採用上一輪中斷的 blind-rim07、gate-curve-wide。

## R15 · 可還原的試玩版

- 以 7af9c4eed23f244112ef0ebceddc63d966853ebe 為對照，封存 c43e66e5bf0d10f1afb8d8c8c6a0b7353ba3a096。r15/tree.txt、files.txt、diffstat.txt、export.log 和 checkpoints/r15-source.tar.gz。標準包從 play/Play OnlyJump.command 啟動，31 項核對在 play/web.sha256。r15 中所有 .exit 對應同名任務。原生 72 組 94 個 PASS 在 native.log，逐組在 native/，node.log 41 項。復原測試刻意產生且僅容許兩行預期解析錯誤。
- Q60–64、Q66。r15/frozen15.log 從 git archive 獨立抽出遊戲，r15/ridge-check.log 對回含專案設定 408 份檔案。112 條越盒、1,458 條不同起步、1,368 個盒邊取樣。滑板 175 條、308 個方向、16 次不同助跑起跳、8 個邊位控制。r15/check64.log 驗證 132 條落點、50 組摺架和 528 組外側的日誌與 R14E 完全一致。未能到達的組合見 r15/side-288.log 和 side-240.log。
- Q65。r15/early 六跳零跌，遲 0.48 秒。r15/ladder 收短等候後仍遲 0.32 秒，該次預期趕到的斷言失敗。r15/ladder-b 在第 23 站等候目標由 1.45 改 0.80 秒，早 0.50 秒。三場是同一標準匯出和相同 951 × 585 WebKit 觸控環境，實際輸入時刻仍有差異。沒有修改時鐘。Dock.json 指出從兩段 play.mp4 取最後兩跳，保留原速和聲音，5.56 秒切換，262 幀共 10.48 秒。六個輸入、結果、實錄音軌及影片的時間對照在各自的 data.json、waveform.json、audio.json、mux.json 及 crosscheck.json。
- Q67。r14/song-red.log 三種結果都用 summit.wav。r15/voices.log 在原生引擎檢查準時、±0.001 秒、遲到兼齊章、靜音、續玩和普通結算。arriveSynth.log 新增三段共 155,364 bytes，19 個原有音檔位元組不變。arrival-sound.log 以首段 0.87 秒的波形比對十場真實遊戲混音，逐一列出四種候選相關值、峰值及滿幅取樣。r15/hero、hero-ch、full 為金旗，early、ladder、latefilm 為遲到，ladder-b 為趕到。並非真人盲聽。
- Q68。r15/arrival-red 展示舊版問題。r15p/compact-webkit 為工作中的八尺寸檢查。r15/arrival-webkit、arrival-chromium 以測試落點取得正式、續玩及練習結果，只驗排版、時間、焦點可達性與資料清除。另以同一個顯示函式測準時、齊章及遲到兼齊章。正式通關結果見 r15/hero、gold、early、ladder-b 的 summit.png，未用跳站畫面充當正常通關。
- r15/story15.log 八場匯出測試。hero 為 24 跳零跌及 24 連跳，hero-ch 亦是 24 跳零跌但尾段曾斷連。gold 是包含暫停、四章重播、完場重看、換角度及儲存照片的另一局。late 是練習遲到仍可重播，full 及 miss 是保留完整章和失去其中一章的另兩局。high15.log 及 mediaRest15.log 記錄影片對齊及解碼。OnlyJump.json 對應同一局 9 段原速片，無配樂或調色。

### R15 · 自救、重試及字幕

- Q64。對照 r12a、r13b 原有的兩次進場，另在 R15 標準包從起點全程用網頁觸控事件。r15/rescue-tap-d 的摺架、前環、機身高度依次約 6.72、7.88、8.45 m，r15/rescue-ch-b 是 6.85、7.89、8.45 m。先 55% 推幅再全推，鏡框的提示仍為機頂，第二跳到機身才顯示相紙。兩局均 26 跳、零次計分跌落、四章登頂，早 4.88 秒和 5.10 秒。看兩套 stop-10、rescue-lens、rescue-top、stop-11 及 summit 原圖，連同 data.json、play.mp4、原生錄影 session.webm 及音訊。與 r15/climb-webkit、climb-chromium 在三個尺寸把角色放到摺架再跳分列。
- Q64 局限。WebKit 首次 rescue-tap 跳短跌街，-b 直接落鏡框，-c 由摺架跳回低位，-d 才完成。Chrome 首次 rescue-ch 做到自救並早 2.67 秒登頂，但第 18 站區域沒有觸發指定連跳演出，全套斷言失敗。-b 完成。這些結果不能換算成人類勝率，也沒有把首輪 timed15 的失敗改成通過。
- Q59。Recovery.json 從 rescue-tap-d 原速取第 24.56 至 33.88 秒，r13b/Recovery.json 為舊版。兩套 22 個影格錨點，絕對偏差中位 17 和 13 毫秒，26 個起跳波形全數匹配，音軌對齊偏差分別約 −4.67 和 −1.33 毫秒。frameclock-rescues、movie-audio-rescues、filmRec15。這兩個 MP4 直接從 WebM 首次轉碼，沒有舊 H.264 需要複製或比較。保留輸出視訊雜湊和完整解碼結果。
- Q68。tests/arrival-ticket.cjs 在凍結後另加金旗、準時和遲到齊章的三種圖案檢查。r15/tickets15.log 記錄 WebKit 27.2 和 Chrome 160.0.8195.45 各八個尺寸，補充的三種排版情境只呼叫顯示函式。r15/prints15.log 包含兩個引擎三種尺寸的兩跳、相片下載、重播、背景、中斷及重開操作。模擬 WebGL 事件不代表硬件損壞實驗。

### R15 · 第二輪覆核和存檔

- 獨立 Sol 唯讀覆核的範圍為 Q63–68。見 review/r15-initial.md 及 review/r15-recheck.md。初審要求同版兩局六跳一勝一負，以及兩個瀏覽器的低層進場和自行登頂。複核後為 Approved with minor notes，未見此範圍內的實證阻塞。外側三個舊走位、舊版的 0.03 秒和純排版測試已分開說明。此結論不代替整體驗收。效能及手記由實作者複驗。
- r15/save-webkit.log、save-chromium.log 及各自 .exit 均成功。16 和 17 個完成標記，涵蓋雙分頁、交接、舊檔、重載、練習、暫存隔離、寫入中斷及復原。Chrome 另測強制結束重開，已確認進度保留，未完成寫入不納入。只使用本機隔離資料。r15/boot.log 包括左下 19 px 拖動及可見跳躍，duo.log 記下十次不同視窗的跳數。WebKit 裝置尺寸模擬和真機分開。
- r15/raw15.log 直接核對兩輪原生原始日誌、額外的 Q64–68 斷言、六局真實結果和五次未達操作目標的嘗試。最初 receipt15 在彙總檔尋找兩行刻意的解析錯誤而失敗。正確位置為 native.log 和 archive-native.log，兩者各兩行。native15.log 僅截取彙總，另驗不得出現錯誤。ridge-check.log 從 ridge15.zsh 產生，結束碼在 ridge15.exit。

### R15 · 同畫質全程及覆測次序

- r15/paced15.log 以原版、候選各一局交替。control/wk1、r15/wk1 及 control/ch1 登頂。r15/ch1 到第 4 站時本機測試中斷，沒有完整數據或結束碼，原始 ch1.log 保留。中斷標記 ch1.interrupted 只用來指明最後記錄的站號。重啟後再核對兩個端口各自回傳的網頁與本機匯出一致。r15/pacedResume15.log 從第二輪開始原樣續跑，12 局有 11 局達標，回傳 1。control/wk2 第 15 跳失手，保留原版回街記錄。
- 原有四輪每個引擎各有三個配對。首次計算以 WebKit 1、3、4 和 Chrome 2、3、4 為準，r15/first-budget/ 內保留原表。WebKit 的 1% low 41.71 → 37.36 FPS，下降 10.43%，實跑開局由 2,847 → 3,160 ms。Chrome 開局由 3,137 → 3,495 ms。有三項相對預算觸發複驗。
- r15/extraRun15.log 以補回次序平衡為目的。WebKit 先候選、再原版，用編號 6 選偶數的執行次序，沒有執行編號 5。r15/wk6 24 跳零跌，1% low 40.3 FPS。control/wk6 第 14 跳失手，結束碼 1，這對不能消除初審警示。Chrome 用編號 5 先原版、再候選。先後次序、逐局檔和第一次未成功的配對均可追溯。未剔除任何達到 24 跳零跌的配對。
- r15/ch2 入場 27.464 秒。r15/serve-sample-start.log 記下本機伺服器的 wasm 請求至音訊 worklet 請求相隔約 27 秒，不足以歸因於某個載入階段。獨立 r15/cold.log 逐次記錄 DOM、首次 WebGL、遊戲讀檔、更新及 ready。Chrome 新版分別 3.295、3.247、3.235 秒。WebKit 新版 2.657、2.653、2.701 秒。十二次均在 5 秒內，不能抵銷有操作局出現的長載入。
- r15/runtime.md、runtime.csv、runtime.json 包含整局比較、失手、額外冷啟動及逐項門檻。stalls.md、by-stage.csv 和 slow-intervals.csv 列出同一組完整配對的分段，包含每個超過 25 ms 的樣本所屬時段及上一個起跳時間。false 表示超出預算。r15/validation15.log 另驗原始畫質、站數及統計計算，不把計算正確當成達標。

### R15 · 靜止取樣、試玩包與核對

- Q11 原始 r15/cost15.log 的 9 項有 8 項通過，scenery.log 和 scenery-repeat.log 均在黃昏 594 × 368 錄得 105 個突變像素。scenery-view/、scenery-orig/ 是 WebKit 未改取樣方式的 4 組對照。兩個小橫屏靜止樣本的突變都在 x 546–548、y 116–150。前五區零突變。lineRed15.log 的 computed visibility 仍為 visible，連線位於 x 547–549、y 116–268。舊測試只隱藏文字，道具圖示盪動令連線隨之橫移。原版在這個角度沒有穿過該區。
- 改動只在 tests/scenery-motion.cjs，以 pickupLayer 連同文字、引線一起隔離，另斷言連線確實不可見。遊戲和取樣範圍、18 個畫格、色差 24、靜止必須零、平移比率低於 0.0022 全部不變。scenery-final.log 和再次留圖的 scenery-proof.log 均為靜止 0、平移 251/347280、413/875008、257/347280、409/875008，四組與原版完全一致。道具啟用時的觸控、連線、收取及重疊檢查另見 pickup.log，遊戲沒有隱藏此線。不能引申為所有視角都無閃爍。
- reportFinal15.log 逐一核對 8 場操作、25 組功能、4 組相片與自救、2 組票面、9 組負載及畫面共 48 份記錄。只替換上述一份測試結果，要求兩次原始失敗和修正後四組實際數值都符合。report15 是首次生成核對腳本時的字串語法失敗，未得結果。r15/validation15.log、review/album15.log 另列整局量度和離線頁。手記測試兩個瀏覽器各七種視窗、19 組畫面、9 個章節、7 段影片來源和 4 枚印章的遊戲重播，另有相片及紙盒逐步對照。
- 可用本機手記 index.html、試玩目錄 play/、操作 RUN.md、還原 REPRODUCE.md、空白 TEST_SESSION.md。final/tree.txt 為完整交接樹，final/after-freeze.txt 只列凍結後的文件和測試，final/files.txt 和 diffstat.txt 列相對基準的差異。checkpoints/final-source.tar.gz 與 final.patch 供還原。scripts/ 收錄命令與量度程式，reproduce.zsh 可在新測試目錄選擇執行。manifest.sha256 校驗整份本機交接內容，不包含它自己。

## R16 · 雨後金灣

證據包 Harbour-WwVjM6jV，before/revision.txt 記錄原始版本。before/real 為第一次標準匯出錄影，before/poses 為 WebKit 隔離機位，兩者不可混作幀時間。第三方遊戲的參考畫面和檔案不隨包提供。

| 項目 | 可覆核資料 |
| --- | --- |
| Q69 同機位 | index.html 包含 39 組站位和一組標題。WebKit 27.2，951 × 585 CSS。before、after 內的 poses 和 golden 為同一組參數，after/qa5.log 和 review/views0b.log 記下實際站號。review/views0.log 的舊鞋底站位未穩定，已用較高起點重拍兩邊。P5 與 P6 唯一執行差別為 Web 預熱，見 after/web-warmup.diff 及兩邊的 game-files.tsv。 |
| Q69 移動 | review/shimmer3.log 黃昏 594 × 368 超標 1,221 / 347,280。review/p4.log 的診斷計數仍為 860。保留原測試，加入枝葉邊緣抗鋸齒和九點取樣後 after/shimmer5.log 四組靜止為 0。黃昏小、大和夜間小、大移動突變 413、743、287、472，全部少於 0.22%，但比 before/shimmer0.log 的 251、413、257、409 多。 |
| Q70 樹蔭及角色 | review/nativeTry.log 曾在第一棵樹位置失敗。共用真實變換後，review/bake5.log 在 headless 及原生 Metal 後端通過日夜、反射及碰撞核對。after/native5.log 及 native-by-suite 為調整 Web 暖機前的原生回歸，72 組 94 個完成標記。只有 recovery 兩個故意毀損檔案的預期解析錯誤。另見 after/trees6.log，66 段主支路共 14,256 條線，14 次包圍盒候選，無樹面相交。範圍限於腳本的站位、視角及該時刻的移動物。 |
| Q71 轉鏡 | review/step5 及 review/identify.log 記錄第 12 站首圈第 74 幀的新連結。review/programmes.json 為未受電視燈照射的樹材質辨識結果。修正後 after/checkpoint-pacing.log 與 before/chk0.log 相同，四區中位 draw 為 247、214、428、306，額外連結全為零。after/mobile-pacing.log 和 mobile-render-cost.log 分報暖機、像素、夜間及姿勢。 |
| Q71 整局 | measure/pairA、pairB、pairC 的記錄及各自退出碼，before 及 after 之 wk1–3、ch1–3 原始畫格、輸入及主機樣本。每局實際完成 24 跳，零跌落，無運行中連結。另一輪 12 次獨立啟動在 measure/boots。measure/final.log、measurements.json、segments.json 為整合結果。額外 before/wk0 是開發中的非配對樣本。 |
| 核對與還原 | REVIEW.md 為獨立覆核界線與實作者補查，REPORT.md 列實測結果。play/web.sha256 逐檔核對交付版，after/tree.txt、paths.txt、files.txt、changed.sha256、OnlyJump-R16.patch 和 REPRODUCE.md 提供本機還原資料。 |

試玩包只在 loopback 測試。after/film6.log 對應 24 跳 0 跌落、01:11.12 的實際遊玩。before/baseline.log 的錄影第 21 跳跌至第 4 站，結束碼 1。兩段無聲實錄均在各自的 run.mp4。review/video.log 驗證 40 對圖及 2 段影片可在離線頁開啟。after/shimmer6.log 與 P5 四組結果相同。after/visual6.log 記錄回流玩家 19 種視窗及夜景、油畫、續玩切換。

追船診斷只在暫存試玩頁變更進度圖的合成方式。measure/chase.log 首輪沿用各平台中心計力度，四局都在第三跳失手。練習沒有寫新書籤，因此改用實際起跳區計算搖桿幅度，沒有替換遊戲位置及碰撞。measure/chaseB.log 四局都完成六跳，但兩次實驗圖示寬度與 18 px 的嚴格等式不符，保留失敗。measure/chase-assessment.log 的最高寬差為 0.000008 CSS px 以內。超過 25 ms 的間隔兩組分別 7 → 8、34 → 11，未達兩組都下降三成的條件，未採用此改動。尚未確認 WebKit 末段慢幀的單一原因。

## R17 · 海風洗衣街

交付夾 GoldenHour-WW70jNiI。before/fresh、before/poses、measure/red、measure/probe 分別保存正式全程、測試機位、尾段重現及隔離實驗。診斷使用替代提交的片段不可當成出貨畫面或效能。

| 項目 | 驗證 | 驗收包內的證據 |
|---|---|---|
| 兩條還原路徑 | R15 累計補丁對 R16 加本輪補丁，SHA-256 校驗後作逐檔比較 | scripts/restore.zsh、after/restore.log、after/changed.sha256 |
| Q72 軟墊、木器、布篷 | 舊版失敗測試、23 鏡位的 WebKit 實際輸出、外框與碰撞 | before/material-red.log、review/qa3.log、after/captures.log、index.html |
| Q73 洗衣街 | 織紋、玻璃深度、暫停和重播，核對獨立意見 | before/weave-red.log、before/rim-red.log、review/qa3.log、REVIEW.md |
| Q74 正式匯出 | 實際遊戲與攝影副本分開。所有嘗試列入紀錄，未完成路程不混入中位數 | after/verified-source.log、measure/attempts.json、measure/measurements.json、measure/per-zone.json、REPORT.md |
| 驗收入口 | 只綁定本機，核對 31 個傳輸內容與 WASM、PCK 類型 | play/Play OnlyJump.command、after/launcher.log、play/web.sha256 |
| Q74 介面重繪定位 | 三輪共 33 次第 19 站短測，分開標示凍結診斷和保留完整功能的候選 | measure/cycle.log、measure/isolate.log、measure/paint.log、measure/conclusion.md |

## R18 · Pacing-hhL0vtly

* 基準、舊版預算失敗、時序干預與分項追查分別見 before/commit、before/repro.log、measure/phase.log、measure/layers.log。原始時間序列保留於各自子目錄。封存 R17 版本的 31 個檔案核對見 before/package.log。

| 範圍 | 驗證方式 | 驗收包內的路徑 |
|---|---|---|
| 顯示及觸控 | 第 19 站實玩及五種尺寸的邊界檢查 | before/hud-red.log、after/chase-hud.log、after/chrome-clock.log、index.html |
| Q75 | 三對、每側九次，均有真實飛船位移及遊戲時間變化 | measure/station.log、measure/stations.json、scripts/station.cjs |
| Q76 | 各次配對與主機負載分列。沒有完成的試次不算入中位數 | measure/attempts.json、measure/per-zone.json、measure/load.log、measure/budgets.json |
| 恢復及重測 | 還原至空白目錄、核對清單、分開取樣 | REPRODUCE.md、after/restore.log、after/validated.log |
| 冷啟動及畫質核對 | 每瀏覽器每版本三次，逐項比對遊戲包及實際繪圖尺寸 | measure/boots/data.json、measure/segments.json、after/parity.log、after/scenes.log、after/launcher.log |

## R19 · Glide-l5vtU9ee

* 基線身份、改動及復原見 before/commit、before/tree.txt、before/source.log、before/package.log、before/restore.log。WebKit 實跑見 before/wk1、before/game。
* 轉鏡起跳、尾段練習、輸入對照與字寬診斷見 measure/probe.log、measure/six-check.log、measure/contacts、measure/widths.log。停住讀數只用於定位，正式畫面使用原有遊戲時間和高度。

| 問題 | 核對方式 | 驗收包檔案 |
|---|---|---|
| 0.1 米造成移位 | 舊版失敗與調整後的尺寸檢查 | before/gauge-red.log、after/clock.log、after/chrome-clock.log |
| 三組實跳 | 每組預先跳上 19 站，再三次連跳。0、1、2 各有原始檔 | scripts/stability.cjs、measure/steady-base、measure/steady-new、before/steady.log、after/steady.log |
| 同角度對照 | 起點及第 19 站站立、騰空與獨立錄影 | before/game、after/game、index.html |
| 短橫屏和轉屏 | 跳到第 19 站後轉六個尺寸，確認中斷後由玩家繼續 | after/layouts.json、after/layouts.log、before/screens、after/screens、first-attempt/rotation |
| 欄位與單位 | 檢查剩餘距離的 m、目的地四邊、兩個小數點及追逐軌道 | before/gauge-final.log、after/chase-hud.log、after/chrome-final.log |
| 六對完整路線 | 列出所有試次、起跳、接觸及畫面間隔 | measure/attempts.json、measure/matched.json、measure/summary.log、measure/budgets.json |
| 啟動與落地 | 12 次另啟程序，另加兩場逐站回呼計時 | measure/boots/data.json、measure/where.json、first-attempt/wide/measure/landing.json、measure/landing.json |
| 搖桿上沿 | 594 × 368 連跳三組，逐幀對照儀表底部與搖桿頂部 | first-attempt/compact-red.log、after/compact-motion.log、measure/compact-motion |
| 兩次匯出 | 30 個相同資源及只適用於短橫屏的樣式差異 | first-attempt/wide/web.sha256、play/web.sha256、after/compact-scope.log |
| 綜合回歸與復原 | 啟動、原生、Web、影片、兩個基準分別復原 | measure/regression.log、after/web.json、after/native.log、after/restore.log、after/validated.log |

## R20 · Q79–80 落地幀時間

本機交付目錄 Contact-8xQugXqz。基準及還原見 before/commit、before/tree.txt、before/package.log、before/source.log、before/restore.log。原始失敗結果見 before/historic.log、before/firstcheck.log 及 measure/live-1.log。隔離診斷見 scripts/isolate.cjs 及 measure/isolate1.log，不能用作正式全程數據。

R20 第二輪採用獨立資料夾 iteration1 保存撤回的離屏畫布候選。before/fork-webkit 和 after/fork-webkit 下有主線及分支真實截圖、按鈕中心和卡闊。配對量度保存每次失敗。

### R20 · Contact-8xQugXqz

* 本機交付目錄內的 `play/Play OnlyJump.command` 只服務回環地址。配對基線為 Glide-l5vtU9ee 的本機 R19，並非 Git HEAD。兩個版本試玩網址使用不同端口。
* `before/fork-webkit`、`after/fork-webkit` 及相應的 `fork-chromium` 各存六個尺寸的開局遊戲畫面和按鈕座標。`measure/geometry.json` 核對兩次切換。`after/labels-*.json` 額外測試 13 組路線文字。這些版面測試不代表走過每條分支。
* `before/flight` 和 `after/flight` 是由第 18 站實跳至第 22 站的逐站截圖。對照 `after/flight.json`、`after/crossing.json` 和兩邊的 `game/chase.mp4`。影片為另外錄製的 950 × 584 無聲畫面。攝錄試次不計入幀時間。
* `iteration3` 獨立保留 68 px 按鈕候選的六對全程與失敗檢查。`iteration4` 保留字型變更後最長名稱造成 1.828125 px 位移的證據。`interrupted` 保留中斷資料。最終結果分開記錄。
* `after/turn-size.json` 在 WebKit 舊版 233 個、新版 234 個動畫回調中觀察九次改變視窗，其中分別有 195、198 次提示與加速掣同時可見，未見相交。這個結果只適用於取樣的頁面佈局，未涵蓋實機顯示與發熱。

### R20 最終全程及復原

* `measure/attempts.json`、`measure/matched.json`、`measure/input-delta.json` 分列完整場次、對照及起跳點差異。`interrupted/wk2-stop23` 內舊版在第 23 站中斷，`interrupted/ch2-start` 內舊版剛啟動即中斷。兩邊保留並重新配對，未混入正式中位數。
* `measure/math.log` 由逐幀資料核對全程，`measure/contacts.json` 和 `measure/where.json` 分列落地及時段，`measure/budgets.json` 保留未過項目。`after/check-release.log` 對照功能測試結束碼及輸出。功能合格與效能合格分開。
* 用 `index.html` 查看前後畫面、逐站間隔和兩段實際錄影。`REPORT.md`、`REVIEW.md` 及 `REPRODUCE.md` 列明範圍和重測方法。R17 累計及 R19 增量補丁、檔案清單及校驗記錄保留在交付包，未提交本機 Git 索引。

## R21 · 連跳落地回應

外置驗收包 Landing-vwLHwokM。probe/base/data.json 和 measure/landing.json 保留首輪實際存檔提交通知、跳躍及 24 站繪圖間隔。probe/ 下的短測以識別原因為限，只量度接觸觀測點，臨時模式和正規存檔分開。正式結果以 before、after 及 measure 內可配對全程為準。

* 第 21 到 22 站。先用 `tests/chase-hud.cjs` 跑舊版，`before/red.log` 記錄 13 px 偏移與結束碼 1。再看 `after/flag-chrome.log`、`after/chase-hud.log`、`after/compact.log` 和 `after/turn-size.log`。前兩項注入介面狀態，後兩項包含實際練習和尺寸變更。
* 實跳。開啟驗收包 `index.html`。兩版的 `flight/` 是沒錄影時的截圖，`last/sprint.mp4` 是另一次追逐，`game/chase.mp4` 重跑上一輪的動作。測試輸入隨落腳點調整，鏡頭及取樣時刻可有小差異。定位數值見 `after/flight.json`、`after/last.json` 及各版第 23 站的 JSON。
* `after/check.log` 檢查結束碼、預期文字及錯誤。核對兩版遊戲內容用 `after/parity.log` 和 `after/scenes.log`。所有全程嘗試見 `measure/attempts.json`，另查 `measure/inputs.log`、`measure/math.log`、`measure/where.json`、`measure/contacts.json` 和 `measure/budgets.json`。R21 的 Q82、Q83 沿用量度工具內的 Q79、Q80 名稱。覆核範圍見 `REVIEW.md`，重測及兩條還原路徑見 `REPRODUCE.md`。
* `measure/ARRIVALS.md` 保留逐站首幀、下一幀及五幀對照。另以 `measure/overlap.json` 保留原窗口邊界外才結束的停頓。可在 `index.html` 揀 Chrome 第一對，第 22 站，切換到「下一幀」。`measure/series.exit` 為 1，不能把全程通關當成效能達標。
* `probe/finish.log`、`probe/finish-summary.json` 為 WebKit 練習至結算。另在 Chrome 以同一 R21 頁面測試兩種格紋，輸入、渲染及到站紀錄在 `probe/flag-*.json`。額外診斷不併入正式場次。

## R22 · 看見登頂

外置驗收目錄 Summit-FJnp4DXp。上一輪來源 `before/tree.txt` 和 `before/commit`，本機狀態 `before/status`，環境 `measure/environment.log`。執行 `node "$S/finish.cjs" before "$n"` 各三次後，`python3 -B "$S/first.py" before 3` 原版退出 1，見 `before/red.log`。測試不修改正式存檔。另見 `probe/sweep1.log`、`probe/sweep2.log`、`probe/stills-23.png`、`probe/stills-24.png`。額外量測與正式配對分開。

R22 初版候選。probe/portrait-v1-24.png 為正常匯出第 18 到 24 站六跳實跑。probe/panel-v1 是隔離測試匯出，設置站位後真實着地，用於檢查尺寸。兩者不可混用。

### R22 · 五個角色，五種跑法

before/crew 是 R21 實際遊戲場景在受控鏡頭的比較圖，角色跑跳由原有引擎物理推進，非手機截圖。before/crew/look.log 記錄造型掛點及表面數。保留最初發現遮擋的 before/lookbook。

### Q92 · 助跑前都要認得出

首輪檔案包括 before/chooser/selector.png、probe/choose1、probe/crew-ui-1.log、probe/rig-idle.txt 及 probe/team-v2。這輪仍然是製作中版本。

### R22 · 四組輸入對照

`before/poses` 及 `after/crew` 各含五人 15 種視角和姿勢原圖。`before/opener.mp4` 和 `after/opener.mp4` 實際起步，攝影機受控。`after/signature` 包括 0.72 秒的五人勝利姿勢。`after/traits` 有 4 組同輸入及同鏡頭操作對照、原始步進記錄、首度落腳和 ½ 速影片，詳見 `after/distance.log`。`probe/traits-a` 首試兩人有不足 1 mm 高度差、離邊時刻差一步，當次不採用。改為每段都先由平地站穩的狀態起步，保留逐格核對條件。`measure/terminal.json` 包括首幀、首五幀及半秒內新慢幀，`measure/overlap.json` 包括跨窗口的延遲。`measure/series.exit` 及 `measure/terminal.exit` 皆為 1。

### R22 · 四個角色完成全程

R22 的角色實跑在 `measure/roster-attempts.json`。另見 `measure/roster.json` 每欄首個合格樣本、`measure/coverage.log` 及實拍 `after/role-{bun,fish,cone,dino-b}/summit.png`。失敗和中斷的檔案均保留。逐站分項時間見 `measure/work.csv`（192 次）。登頂前 23 站新版繪製呼叫中位 207，登頂時 130。這是插入記錄的場次，與正式配對分開。

### R22 · 登頂的實測取捨

`probe/columns/` 是八個 QA 場次、排版、時間和第一對截圖。門檻保留失敗狀態 `probe/columns.exit` 為 1。`measure/timeline.json` 及 `probe/trace-{after1,before1}/events.json` 保存第 22 站摘要和有關事件。這批資料分開收錄，沒有混入 `measure/summary.log` 的正式預算。

### R22 · 重製來源與選角存檔

`after/rebuild.log` 及 `scripts/verify-cast.gd` 記錄在獨立副本移走四個角色資源和選角圖後的重建。所有網格頂點、關鍵幀、動作時間及選角圖核對通過。`measure/upgrades.json` 由 `measure/transfer.log` 對照 WebKit 和 Chrome 在舊版正式匯出寫入、再以 R22 同來源重開的五份獨立存檔。舊包 1ec89fb9e8c2，新包 6931dd1688ce。兩版使用相同存檔 ID，翻面和退出選單未改動目前及備份內容。

### R22 · 本機驗收節點

本機驗收包 `Summit-FJnp4DXp` 保存於 OnlyJump 的外置項目目錄。從 `index.html` 看新舊版、動作及登頂對照，`play/Play OnlyJump.command` 是只在本機開啟的 Web 試玩包。新舊影像見 `before/tour-*` 及 `after/climb-*`。實際五人選角、跳躍與兩引擎回讀在 `after/cast-*` 和 `after/upgrade-*`。極小螢幕及留影在 `after/arrival-*`，原生逐項結果在 `after/native-by-suite/`。核對 `PERFORMANCE.md`、`REVIEW.md`、`TEST_NOTES.md` 及 `REPORT.md`，勿將 QA 佈置的極端結算局混入正式成績。

## R23 · 連跳與登頂幀時間

本機驗收包 Pacing-GXDAQXmk。起點核對在 before/match.log、before/export.log、before/restore.log。初次實跑在 probe/full-base，門檻重現見 before/full-contact.log。縮短停留及 QA 對照是 probe/fast 和 probe/mini-stock。只按無額外探針的成對全程決定效能結果。

R23 完成記錄同屬 Pacing-GXDAQXmk。compare.html 可查看 27 張原始遊戲截圖，pacing.html 可切換兩個瀏覽器逐站看首幀、首五幀及半秒峰值。after/culling-green.log 及 measure/anchor-report.log 對應幾何及定點。measure/attempts.json、measure/math.log、measure/contacts.json、measure/terminal.csv、measure/terminal.json、measure/overlap.json、measure/budgets.log 保留全程配對、未完成場次、練習及失敗判定。PERFORMANCE.md 和 REVIEW.md 分開計時與覆核範圍。測試套件狀態及還原資料見同批 REPORT.md。

## R24 · 落地存檔與續玩

本機 Jump-lwOq4G0g。before/wk1/data.json 的 offers、writes、results 分別記錄送出、交易完成、鬆手後落點。原始記錄留在外置碟，所有測試使用隔離目錄及本機頁面。

[R24 本機交接] Jump-lwOq4G0g/REPORT.md，resume.html 可直接比較同一跳及重開畫面。before 是 0b55bfb，after 是覆核前初稿，final 是修正轉盤後的本機交付版。原生在 final/native.log、final/native-by-suite，完整路線在各版的 wk1、ch1，額外 WebKit 單跑在 final/wk2。第一跳重開測試在各瀏覽器的 cold.json。根目錄 REVIEW.md 記錄獨立程式碼覆核範圍。
