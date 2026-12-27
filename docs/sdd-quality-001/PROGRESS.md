# 進度 ｜ SDD-QUALITY-001

按 [計劃](MASTER_UPGRADE_PLAN.md) 及 [驗收表](ACCEPTANCE_CRITERIA.md) 執行。日期時間以 UTC 記錄。報告的 PASS 只涵蓋該輪目標。

## ROUND 0 · 2026-12-19 07:52 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | DISCOVER → AUDIT → SPECIFY → PLAN |
| CURRENT COMMIT / VERSION | 7af9c4e，開工時無本機變更 |
| OBJECTIVE | 可重現原版完整手感、弱點與還原點 |
| ACTUAL IMPROVEMENTS | 已建獨立證據庫、實際操作腳本、風險清單和逐項驗收界線。遊戲未改 |
| BEFORE / AFTER EVIDENCE | B1–B8 均為原版；另有獨立唯讀審核。未有 AFTER |
| TEST RESULTS | WebKit 和 Chrome 均完整 24 跳，無傳送。另存失敗旅程，53 組原生和 41 項 Node 通過 |
| PERFORMANCE COMPARISON | 首趟相同設定完整 WebKit 平均 60.00、1% low 48.37，Chrome 59.98／51.20 FPS。重複樣本另列，未有修改差異 |
| QUALITY SCORE CHANGES | [原版 16 項](CURRENT_STATE.md)，未改不計差值 |
| REGRESSIONS | 原版作比較基準，無新增回歸 |
| REMAINING ISSUES | 導向、細屏操作、後段可讀性、真機及新玩家驗收 |
| NEXT PRIORITY | R1 先定位目標、教學及已達 Checkpoint |
| VERDICT | PASS（原版建立）。原版體驗為 PARTIAL PASS |

## ROUND 1 · 2026-12-19 08:03 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | IMPLEMENT → VERIFY → REVIEW → ITERATE |
| CURRENT COMMIT / VERSION | 原版加本機 tree 1715d19 → f6cac1f |
| OBJECTIVE | Q01–03。轉鏡後仍知道目標方向，分支可預判，已達不等於復活點 |
| ACTUAL IMPROVEMENTS | 指針使用對準按鍵的同一方向。13 個分支有預覽。做過對準或有效加速起跳便讓出提示位。首次三站教學完結不聲稱學懂。跌街顯示起點，已到達保留 |
| BEFORE / AFTER EVIDENCE | B1、B2 → r1b/first、r1b/views。可看到腳凳、木枱及跌落後的資訊差異 |
| TEST RESULTS | 首次原生未有方向、舊 Web 沒分支說明均失敗。原生 4 方位及 13 岔路通過。新版 Web 轉向、教學、七跳後跌落、5 個視窗、10 個 Duo 變化、360 角度道具避讓均通過 |
| PERFORMANCE COMPARISON | 原版三趟完整 WebKit 1% low 47.15–48.37。此輪不聲稱提升，待末輪同路對照 |
| QUALITY SCORE CHANGES | 新手 62 → 71，主觀。改善可做的下一步、手動提示和分支可預測性。真人未驗 |
| REGRESSIONS | 首稿道具遮木枱，修正投影避讓。來回切換岔路會永久收掉教學，改為暫時隱藏。兩個失敗均在新匯出重測 |
| REMAINING ISSUES | 低位誤導仍在，暫停頁需要捲動 |
| NEXT PRIORITY | Q04–05 實體起跳及中繼落腳 |
| VERDICT | PASS（本機方向及選路範圍） |

## ROUND 2 · 2026-12-19 08:26 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | IMPLEMENT → VERIFY → REVIEW → ITERATE |
| CURRENT COMMIT / VERSION | 本機 tree 33cc5c2，基準 7af9c4e |
| OBJECTIVE | Q04–05。在真實低面提示一個跳得到的落腳，保留原來跳法 |
| ACTUAL IMPROVEMENTS | 在音響、相機、車、紙盒及梯級，按腳底到目標的高低差改變提示、手動對準及可選橙圈。相機分兩次攀高。關掉救場指引便復原。沒有改動碰撞、跑速、跳高、踏點 ID 或書籤 |
| BEFORE / AFTER EVIDENCE | B3、B5、原版 /poses/low 和新版 r2a/poses/low。WebKit 測試情境三跳，見 r2a/recover。頭兩跳不重複加站或連跳，第三跳到滑板 9.22 m，零跌 |
| TEST RESULTS | 原版於 6.85 m 顯示滑板。首輪建議步行上相機頂實測受阻。第二跳改為推盡，原生三個方向皆可接滑板。另四個低位、關提示、冷讀、13 個岔路回歸通過。55 組原生，70 個成功標記，41 個 Node 測試。WebKit 七個實際角度及觸控通過 |
| PERFORMANCE COMPARISON | 物理設定不變。沒有用局部錄影估算效能，完整比較在 R5 |
| QUALITY SCORE CHANGES | 關卡節奏 67 → 75，主觀。低位能交代下一步。未有人類通過率 |
| REGRESSIONS | 第一次操作腳本把每兩秒才檢查的安全書籤當作即時位置，第三跳算出非有限值，沒有發出。重跑用手動對準、固定推幅及 15 幀助跑，實際通過。保留失敗紀錄 |
| REMAINING ISSUES | 低位為抽樣，不代表所有邊角。音響背面可遮到角色，滑板噴射器引線穿過玩家，列入 R4 實景複查 |
| NEXT PRIORITY | Q06–08 小屏暫停，正式登頂、分段練習和其他模式隔離 |
| VERDICT | PASS（已測低位及恢復路線） |

## ROUND 3A · 08:28–08:47 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | Owner 實玩意見 → 重定目標 → 實作 → 兩次調整 |
| CURRENT COMMIT / VERSION | 7af9c4e 加本機 tree 3f79566 → b239e8b → cac2e21 |
| OBJECTIVE | Q15–19。唔使等到高位就有新玩法。每個動作逐步改變最後一段嘅勝算 |
| ACTUAL IMPROVEMENTS | 第 2 站穿郵章，7–9 站接拍，11–12 站跑跳引出雙車，18 站起跳先開追船賽。計時、賽果及重播與正式紀錄分開。未趕上仍可正常完成 |
| BEFORE / AFTER EVIDENCE | 原版 B8 → r3a/journey2，之後以 r3b/chase2 及 r3c/chase、chase-slow 比較。完整 24 跳首版齊中三項，練習六跳第二版早 0.40 秒，改航線版早 0.43 秒及遲 2.18 秒 |
| TEST RESULTS | 最早落枱沒有郵章。新版在真實落點、超時、重複、重開、暫停和重播測試通過。零加時練習以臨時解鎖 18 的資料開局，隨後用觸控完成。沒有等候時間加罰 |
| PERFORMANCE COMPARISON | 錄影只作演出、時間及操作證據。R5 使用固定控制器另跑 |
| QUALITY SCORE CHANGES | 策略深度 72 → 78（主觀）。三個決定有延後回報。原定 18+3 秒在第一次實跑太寬，改成 15+3 秒待玩家測試 |
| REGRESSIONS | 郵章與道具標籤重疊，修正投影避讓後回歸 360 角度。飛船與高度計、升降台重疊，兩次換航線。最初網格產生器報錯，改查實際頂點陣列並重測 |
| REMAINING ISSUES | 錄影嘗試分別在第 10、16、21 站失手。第 21 站練習腳本不能用書籤推算，改用全速實跳；兩次第 16 站失手另開 R3C |
| NEXT PRIORITY | 屏幕操作、分段練習、起跳容錯及聲畫分辨度 |
| VERDICT | PARTIAL PASS |

## ROUND 3B · 截至 08:54 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | IMPLEMENT → VERIFY → REVIEW |
| CURRENT COMMIT / VERSION | 7af9c4e 加本機 tree cac2e21 |
| OBJECTIVE | Q06–08。小屏暫停不捲頁，登頂可直接開練最花時間嘅一段 |
| ACTUAL IMPROVEMENTS | 操作與設定分層。分段只計今次到站，缺段留空，平手或比紀錄慢都有今次數據。按鈕交回遊戲檢查解鎖，練習和特殊模式沒有正式分段 |
| BEFORE / AFTER EVIDENCE | r0/views/594-pause → r3c/views/594-pause；r3c/summit、summit-chrome 是獨立 QA 場景的可見度和操作樣本，短時間不代表真實攀登 |
| TEST RESULTS | 57 原生組，72 PASS 標記，41 Node。暫停 8 組尺寸，結果頁兩個引擎各 5 組。WebKit 16 個存檔標記、Chrome 17 個含獨立程序終止及再開。無生產資料 |
| PERFORMANCE COMPARISON | 保留完整畫質，本輪未作前後幀率主張 |
| QUALITY SCORE CHANGES | UI／UX 60 → 77，內容與重玩 74 → 80（主觀）。能直接重練，短橫屏重開不必尋找頁底按鈕 |
| REGRESSIONS | 原版按鈕超出範圍，首版佈局調整後回到焦點及二次進入已驗證。尚須全模式再驗 |
| REMAINING ISSUES | 真機安全區、實體拇指及 5 人可用性測試未驗。補跑完整自然抵達的結果卡 |
| NEXT PRIORITY | Q20–21 電纜轆和鋼樑 |
| VERDICT | PASS（指定本機操作、跨模式及存檔範圍） |

## ROUND 3C · 08:50–09:01 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | VERIFY → REVIEW → ITERATE |
| CURRENT COMMIT / VERSION | 基準 7af9c4e，本機 tree 273a98b |
| OBJECTIVE | Q20–21。修正電纜轆絆腳及中段連續五跳缺乏新要求，令精準落腳有獨立回報 |
| ACTUAL IMPROVEMENTS | 在轆側處理 16 cm 木邊，預計落點一併計入，沒有擴闊鋼樑。落中黃格有發條鯨躍，提供第四次機會，仍最多加三秒，齊章有金旗 |
| BEFORE / AFTER EVIDENCE | r3b、r3c 的 journey 在電纜轆失手。r3d/journey 實跳 24 站及四章，早 1.58 秒到。見同目錄 play.mp4、whale-peak 及 summit |
| TEST RESULTS | 固定四個起步位置、11 個助跑時長，由 6/44 到 42/44，保留原有成功時間。舊轆面書籤、主線、窄位落點、邊緣失手、重複落腳、練習及紙飛機重疊均另測 |
| PERFORMANCE COMPARISON | 局部物理回歸只反映輸入窗口，不估算幀率或玩家成功率 |
| QUALITY SCORE CHANGES | 關卡節奏 75 → 79，難度和平衡 68 → 74（主觀）。黃格容許玩家自選挑戰，普通跳依舊可以繼續 |
| REGRESSIONS | 曾試修改轆的實體形狀，會移動舊支承，已撤回。首版跨步 40/44，在成功區間內夾雜失敗，修正後無斷點 |
| REMAINING ISSUES | 中段風險與飛船秒數尚待真人判斷。道具和新事件使用相似提示音 |
| NEXT PRIORITY | Q09–10 起跳節奏、可辨識的聲音和道具近景 |
| VERDICT | PASS（指定操作與演出） |

## ROUND 4A · 09:01–09:05 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | IMPLEMENT → VERIFY |
| CURRENT COMMIT / VERSION | 7af9c4e 加本機 tree c343977 |
| OBJECTIVE | Q09。區別真正起跳、無效請求、衝刺和不同集章事件 |
| ACTUAL IMPROVEMENTS | 在真正起跳的同一物理步更新軌跡及回報。鞋底蹬地、衝刺帶風及七種事件短聲共九個自製聲音。停玩時清掉短聲 |
| BEFORE / AFTER EVIDENCE | r0/wkfilm1/events.wav → r4a/journey2/events.wav，同一組對應動作、遊戲內混音。後者實跳 24 站，齊章早 1.52 秒 |
| TEST RESULTS | 跳躍請求未實現時不計數，普通、助跑、無效空中再按、靜音、背景、重開逐項檢查。加速無畫面探針曾留音訊資源，按現有音訊組的實時上限重跑後無剩餘 |
| PERFORMANCE COMPARISON | 原版混音峰值 −10.1 dBFS，候選 −9.2 dBFS。整段皆無削波。實際 Web 回報分布另外量度，不能將固定步測試當作手機觸控延遲 |
| QUALITY SCORE CHANGES | 音效與回饋 66 → 78（主觀）。聲音可分清助跑、接拍、飛車和船號。手機揚聲器未驗 |
| REGRESSIONS | 第一次 journey 在相機低位未能直接跳到滑板，保留記錄。低位需要上攀，不把當次失敗列入完整旅程 |
| REMAINING ISSUES | 混音輸出與耳機／外放主觀驗收有別。高低差場景仍需驗收 |
| NEXT PRIORITY | Q10 可玩物件結構和接觸面 |
| VERDICT | PASS（原生起跳時序、Web 混音） |

## ROUND 4B · 09:05–09:09 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | IMPLEMENT → VERIFY → REVIEW |
| CURRENT COMMIT / VERSION | 7af9c4e 加本機 tree eeb4975 |
| OBJECTIVE | Q10。令前段與碼頭、洗衣場的表面有可讀的結構 |
| ACTUAL IMPROVEMENTS | 絲絨滾邊、轆芯木紋和五金、鋼樑接縫、航空包裹摺口、招領枱夾具和摺梯防滑面。共六件，每件一個靜態表面，保留原碰撞 |
| BEFORE / AFTER EVIDENCE | r0/poses → r4b/poses 同機位照片，rung 取 r0/verified。以實際遊戲晝夜測試場景檢查，天上纜車及動畫相位可不同 |
| TEST RESULTS | 61 組 Godot、76 個 PASS 行及 41 項 Node。保留對故意損壞資料的兩行預期錯誤。每件新增 504 至 1236 三角面 |
| PERFORMANCE COMPARISON | WebKit 及 Chrome 0、6、12、18 站轉鏡及走跳 draw 中位為 247、214、428–429、306。均 1337×822、4× MSAA，未新增程式連結。未據此宣稱手機更快 |
| QUALITY SCORE CHANGES | 模型與動作 75 → 80，畫風一致 79 → 82（主觀）。偏重物件實感，沿用角色骨架 |
| REGRESSIONS | 初版局部網格超出預算，降低小鉚釘多邊形數後達標。未調低渲染質素 |
| REMAINING ISSUES | 低角度音響旁的角色與高面重疊。出發站的短暫提示難以重溫 |
| NEXT PRIORITY | Q22 本局目標可重看；Q23 鞋側視線 |
| VERDICT | PASS（近景和繪圖預算） |

## ROUND 4C · 09:12–09:16 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | IMPLEMENT → VERIFY → REVIEW |
| CURRENT COMMIT / VERSION | 7af9c4e 加本機 tree 6dd3285 |
| OBJECTIVE | Q22。玩家隨時查漏了哪一跳，保留未見過的演出 |
| ACTUAL IMPROVEMENTS | 暫停或登頂後主動翻看本局船票，四個動作和秒數跟遊戲同步。重返音響要重新經過黑膠。冷續玩不繼承舊船票 |
| BEFORE / AFTER EVIDENCE | r4a/journey2/summit → r4c/ticket/first-ticket 及 r4c/summit。另有真實早段實跳、重開及休眠測試 |
| TEST RESULTS | WebKit、Chrome 實跳到第三站顯示 1/4 和 16 秒，返街保留，重開為零。終點五個尺寸與練習隔離通過。WebKit 八尺寸暫停通過。Chrome 594×368 切換說明時兩欄暫時同時打開 |
| PERFORMANCE COMPARISON | 只在進入暫停或結算時填充票面，沒有新增常駐動畫。未量度速度改變 |
| QUALITY SCORE CHANGES | 內容與重玩 80 → 82（主觀）。有可選的第二局目標和團隊以外可讀的操作說明 |
| REGRESSIONS | Chrome 同步讀到兩欄俱開。追蹤事件發現第二欄變更後約 14 ms 才收起另一欄 |
| REMAINING ISSUES | 獨立唯讀審核此 tree 判定 Needs fix。Q16 在音響低位看不到倒數，教學另查加速按掣亦未完全吻合實際起跳 |
| NEXT PRIORITY | Q23–24 低位視線、倒數、互斥控制及 Q26 |
| VERDICT | PARTIAL PASS |

## ROUND 4D–E · 09:16–09:22 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | REVIEW → ITERATE → VERIFY |
| CURRENT COMMIT / VERSION | 7af9c4e 加本機 tree 1528867、8a02798，倒數補丁納入 75c9cd7 |
| OBJECTIVE | Q22–24。短屏展開選項即時互斥，確認音響旁的視線及倒數 |
| ACTUAL IMPROVEMENTS | 兩個 details 使用同一組別。凹陷的掃描模型才補測腳側射線。轉鏡方位由玩家控制，保留現有起跳規則。計時開始後，上攀、扶邊及救場時仍有倒數，低位不催玩家跳向未能到達的黑膠 |
| BEFORE / AFTER EVIDENCE | r4c/options-timing.log → r4d/pause-ch.log。r4b/poses/radio → r4e/poses/radio 及 r4e/aligned/radio-aligned。倒數實景待最後匯出 |
| TEST RESULTS | Chrome、WebKit 八尺寸通過。原有 6480 機位、九物件連續轉向與縮放通過。低位五個位置各量 120 方位，測得中線原本已通，個別鞋側有遮擋；修正指定左鞋和倒數，驗證暫停不消耗時間 |
| PERFORMANCE COMPARISON | 未重開高成本的三角面形狀掃描，場景完整度保留。全程預算另驗 |
| QUALITY SCORE CHANGES | 空間層次 73 → 76（主觀，含早期道具標籤修正）。手動望向反方向時仍有高角度，改善只在局部 |
| REGRESSIONS | 首次左鞋測試與兩個倒數測試均先見失敗。修正後通過。視線無法保證每個造型每幀整隻鞋可見 |
| REMAINING ISSUES | Q26 教學未共用跑跳判定。演出重播被普通連跳蓋過 |
| NEXT PRIORITY | Q25 每章對應重播及 Q26 教學判定 |
| VERDICT | PASS（指定鏡位、互斥及原生倒數） |

## ROUND 4F · 09:21–09:26 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | IMPLEMENT → VERIFY → REVIEW |
| CURRENT COMMIT / VERSION | 7af9c4e 加本機 tree 75c9cd7，Q26 在 df8adc9 |
| OBJECTIVE | Q25–26。精彩重播可自行挑選，快速放開加速鍵仍按實際離地速度完成教學 |
| ACTUAL IMPROVEMENTS | 撳已獲印章重看該跳。保留原機位兩側的飛車及鯨魚，另有原來的電影鏡頭、半速和直屏短片。離開重播返回原張船票。地面跑跳統一用同一速度判定 |
| BEFORE / AFTER EVIDENCE | r4a/journey2/summit 的最後一次連跳 → r4f/ticket/first-ticket、stamp-clip。r4/release-red → release-green |
| TEST RESULTS | 兩個瀏覽器實跳、重開與重播返回。原直屏輸出 540×960 兩者都可解碼且取樣有移動。鯨躍逾八秒可重看，記錄、時間、飛行和鏡頭復原。四段共 305 個樣本引用，重回選單清零 |
| PERFORMANCE COMPARISON | 原有骨架記錄共用，無背景錄屏。四段上限 400 項，RSS 另量 |
| QUALITY SCORE CHANGES | 內容與重玩 82 → 84（主觀）。可以重現自己錯過的動作，未以程式測試代替喜愛程度 |
| REGRESSIONS | 原來八秒重播不足以留住鯨躍；改後仍可另播普通精彩片段。快速鬆手教學測試先失敗再通過 |
| REMAINING ISSUES | 完整後段片段、橫屏實際解碼、跨模式、完整資源量度及獨立複核仍在 R5 |
| NEXT PRIORITY | Q11–14，實測和本機可玩交付 |
| VERDICT | PARTIAL PASS（候選實玩及影片覆核未完） |

## ROUND 5A · 09:26–09:45 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | VERIFY → REVIEW → ITERATE，Q27–29 |
| CURRENT COMMIT / VERSION | 7af9c4e 加本機 tree df8adc9 → d2175b6 |
| OBJECTIVE | 從相同輸入和整局錄影找出上半段卡腳的原因，修復結算及重播 |
| ACTUAL IMPROVEMENTS | 鞋尖剛擦到琴箱上緣不會瞬間失去全部前衝。保留正面撞擊和原有跳高。印章片段需要錄到真正落地，鯨躍要有跳起的畫面。正式賽果刪去重複的站數，標題不用換行 |
| BEFORE / AFTER EVIDENCE | r5/keys/baseline-1 → candidate-green2，r5/wrap-red2 → r5a/summit，r5/instant-red → r4/harbour_whale-clip3。r5a/journey/play.mp4 是完整錄影 |
| TEST RESULTS | 5×3×3 組指定起步中原有的 30 次仍上高位，改善後共 45/45。兩種瀏覽器的結算、船票、重播、暫停。WebKit 一次 24 跳零跌、四章、早 1.37 秒。另兩次在 16 跳失手跌回貨櫃，保留失敗 |
| PERFORMANCE COMPARISON | 較早 df8adc9 的三次 Chrome 全程接近 60 FPS。WebKit 三次未能同樣走完，沒有把失敗局湊成效能比較。交替冷開中位數 WebKit 3057 → 3226 ms、Chrome 3562 → 3668 ms，均未快過原版 |
| QUALITY SCORE CHANGES | 操作與反應 75 → 78（主觀，限接拍後的起跳與過渡，非硬體反應時間） |
| REGRESSIONS | 第一次修改及第二次仍然只有 30/45，後來才分清楚上升擦邊和真正撞牆。獨立源碼覆核未見阻塞，要求分清不同版本及實際覆蓋 |
| REMAINING ISSUES | 碼頭 13 至 16 跳有兩次失手。沒有手機真機證據 |
| NEXT PRIORITY | 查明拿到全章和跌回貨櫃的兩條軌跡有何差別 |
| VERDICT | PARTIAL PASS |

## ROUND 5B · 09:44–10:03 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | ITERATE → VERIFY → REVIEW，Q30–33 |
| CURRENT COMMIT / VERSION | 7af9c4e 加本機 tree 4796d8a |
| OBJECTIVE | 讓手動對準在碼頭有實際可走的路線，解決長時間跳躍後手臂變形，以及電纜轆上的無輸入滑動 |
| ACTUAL IMPROVEMENTS | 手動對準貨櫃改指向有支撐的表面。下踏時按腳底接觸的弧線抬腳，停下時不再零輸入橫移。關節旋轉和重播結束都保留原有局部比例。沒有改自動鏡頭、平台位置、跳力或畫質 |
| BEFORE / AFTER EVIDENCE | r5/pose/roof-base/land-48.png → r5b/roof-retest/land-48.png。兩邊都連跳 48 次且不重開。r5/bollard/aim-red2 → aim-green，r5/pose/contact-baseline → idle-check，r5a/postcards2/miss → r5b/gold/stop-16 |
| TEST RESULTS | 同一個原生落點探測 19/30 → 30/30。連跳上鋼樑原方向 6/21，新方向 19/21。五個停站位置靜止 60 步，最大水平位移由約 0.82 m 降到 0。108 跳和重播最高關節比例誤差 0。64 組原生測試，79 個通過標記，Node 41 項。WebKit 實跑兩次三章分別早 1.57 和 1.52 秒，另一次收短鋼樑助跑齊四章早 1.57 秒 |
| PERFORMANCE COMPARISON | 此輪沒有同時量全程幀率，重複跳躍只用來檢查比例及錯誤 |
| QUALITY SCORE CHANGES | 模型與動作 80 → 82。操作與反應 78 → 81（主觀）。第 16 跳仍需精準控制 |
| REGRESSIONS | 初次壓力測試約第 136 次出現退化骨骼，即使退出碼為 0 仍列失敗。原版亦重現。修正後 168 組無相同錯誤。重跑有一局 11 跳仍在相機低位。兩次三章完成毋須第四章，當時沒有顯示錯失原因 |
| REMAINING ISSUES | 四章局結算正確但直屏重播比例錯誤，選單實際只有 20 px。與跑到終點分開判定。獨立覆核僅限原始碼和所提供的紀錄 |
| NEXT PRIORITY | Q34–36，重播畫幅、鋼樑下一次可以如何修正、重看追船勝負 |
| VERDICT | PARTIAL PASS |

## ROUND 5C–5D · 10:02–10:15 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | IMPLEMENT → VERIFY → 獨立 REVIEW → ITERATE |
| CURRENT COMMIT / VERSION | 7af9c4e 加本機 tree ccfbe96 和之後的 Q36a 鍵盤／壓線修正 |
| OBJECTIVE | Q34–36a。看清所賺的四個片段、終點差距及下次怎樣落到黃格 |
| ACTUAL IMPROVEMENTS | 開啟時選取手機方向，保留普通直屏片。黃格外的最近距離按實際邊和角落計，顯示一個修正方向。有追船成績才優先重播最後約 5 秒，定格 0.8 秒。原生鍵盤 V 看追船，H 保留普通精彩片段 |
| BEFORE / AFTER EVIDENCE | r5b/portrait-red/stamp-390 → r5c/portrait-webkit/stamp-390，畫面寬約 95 → 328 px。r5b/journey/stop-16 → r5c/miss/stop-16，差 13 cm 收短助跑。r5c/gold 及 late 兩個真實結果的 photo-finish、finish.mp4 |
| TEST RESULTS | WebKit 正式匯出 3 次零跌 24 跳，早 1.52、1.50、1.58 秒（最後一次三章）；另跑 6 跳練習，遲 2.28 秒。四章皆點按、製片、解碼，直 540×960、橫 960×540。早遲決勝、半速和舊片切換成功。Chrome 與 WebKit 另跑前 7 站、轉向、畫面及第一章重播。原生壓線和新舊按鍵入口獨立重測通過 |
| PERFORMANCE COMPARISON | 錄影不作幀率比較。全程聲音取樣峰值 -8.6 dBFS，未見剪波，非手機揚聲器量測 |
| QUALITY SCORE CHANGES | UI／UX 77 → 81（主觀）。直屏片段和可繼續練習的提示更清楚，仍需要真人試玩 |
| REGRESSIONS | 獨立覆核認為 ccfbe96 的原生舊片入口被覆蓋，提示不符。測試重現，修正後可選。另重現遲 1 ms 反而報「早 0.00 秒」，現以真正時間先後決定。這兩項修正早於下一輪整體匯出 |
| REMAINING ISSUES | 同局 7、10、14、21 四次親身看到的連跳仍然同一對飛機。最後 24 站記入一段停在飛出第一刻的演出 |
| NEXT PRIORITY | 讓演出跟街區變換，保留出發節奏與原有操作 |
| VERDICT | PARTIAL PASS |

## ROUND 6–6A · 10:15–10:27 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | DISCOVER → SPECIFY → IMPLEMENT → VERIFY → REVIEW |
| CURRENT COMMIT / VERSION | 7af9c4e 加 486814c、ba79022 兩個本機 tree |
| OBJECTIVE | Q37、38、38a。解決「又是紙飛機」，慢一點仍可看到新演出 |
| ACTUAL IMPROVEMENTS | 每三個連跳按所在地安排原紙飛機、交錯拍翼的紙鶴、相差一拍躍起的紅青魚、七節舞龍。金翼仍在，原先的額外時間、排名、物理都不依賴這些模型。轉軸隨重播倒回 |
| BEFORE / AFTER EVIDENCE | r5c/folds → r6/folds → r6a/folds，每組 70 幀。看 tape-390-37、crane-951-53、wash-951-53、ladder-night-951-53。同姿勢遊戲畫面，另有 r6/full 正常 24 跳 |
| TEST RESULTS | 5 組專項原生測試及 R6A 雙瀏覽器 5 尺寸聲畫取樣通過。R6 WebKit 實跑 24 跳可見兩個新區域。修改後龍尾接縫由 21.7 cm 回到 0，直屏展開時頭部在畫內 |
| PERFORMANCE COMPARISON | 1,176 個實體三角面包括隱藏的，使用同一款紙張材質。R6A 既有 WebGL 開局及第 6 站中位 257、290 個繪圖指令。尚未證明整局流暢度改善 |
| QUALITY SCORE CHANGES | 模型與動作 82 → 84（主觀），不同飛行輪廓和關節可見。未證實真人喜好 |
| REGRESSIONS | 首個直屏版本裁到頭、尾鰭斷開。舊測試第二次暫停時嘗試按已收起的設定、又查舊段落。現已重新按入設定及查移位的連跳紀錄，保留數值門檻。獨立覆核發現終點凍珠。快連跳兩次在 13 → 14 跌回街面 |
| REMAINING ISSUES | 終點靜止及快跑近角。近側資料欄可能遮擋飛行效果 |
| NEXT PRIORITY | 在額外演出前先救回可控制的快節奏 |
| VERDICT | PARTIAL PASS |

## ROUND 6B–6D · 10:27–10:43 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | REVIEW → REPRODUCE → SPECIFY → IMPLEMENT → VERIFY |
| CURRENT COMMIT / VERSION | 7af9c4e 加本機 tree 1dd4c55、35bfbee、3052108 |
| OBJECTIVE | Q39–42。跑得夠快先睇到各區表演，路線亦要容許呢種節奏 |
| ACTUAL IMPROVEMENTS | 終點保留連跳數，手上沒有懸空龍珠。從柱後方主動對準貨櫃，視線會繞過近角。沿電纜轆側走可保留細微助跑。紅魚跨出資料欄，舞龍轉身追珠 |
| BEFORE / AFTER EVIDENCE | r6a/parade 在 13 後失手，r6b/parade 在 15 後失手，r6d/parade/play.mp4 由頭 24 連跳全中，早 5.03 秒。r6a/folds 與 r6d/folds 的 crane-951-53、ladder-night-951-53 同位同時 |
| TEST RESULTS | 原生後側上貨櫃由 0/10 至 10/10，另保留 30/30。七種三跳至鋼樑 7/7，原有電轆書籤可回。R6D 的 65 組原生、41 個 Node 測試通過。WebKit 齊章、實際四段章片和早到片、遲到片均解碼。一般速度早 1.53 秒 |
| PERFORMANCE COMPARISON | 沿用原有顯示網格作三件靜態碰撞。成本需完整遊戲比較。未降低繪圖設定 |
| QUALITY SCORE CHANGES | 操作與反應 81 → 83（主觀）。斜向起步不再一幀彈走近半米。仍有明確失敗位置 |
| REGRESSIONS | 第一次凸面碰撞出現無效值，第二次仍推走角色，兩者都棄用。Chromium 的夾尾跳跌回第 4 站。R6D 漏格測試實得兩章，有別於預期三章。Duo 入口測試逾時 |
| REMAINING ISSUES | 夾尾遠近難辨、第一跳收手早、失敗只靠估計。手機喇叭和操作手感待驗 |
| NEXT PRIORITY | 找出第一跳回歸、試不同夾尾力度，分清環境演出與倒數聲 |
| VERDICT | PARTIAL PASS |

## ROUND 7A–7C · 10:43–11:08 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | DISCOVER → SPECIFY → IMPLEMENT → VERIFY → REVIEW |
| CURRENT COMMIT / VERSION | 7af9c4e 加本機 tree 3175b18 |
| OBJECTIVE | Q43–47。知道幾時需要推盡，知道漏咗幾多，聽到追船壓力，保住第一跳 |
| ACTUAL IMPROVEMENTS | 停在夾尾才提示較遠。紙鶴、魚、龍有不同音色，收章與最後三秒倒數優先。由飛船起航開始，短樂句按玩家進度或餘時變密。少郵章有數字回饋。腳凳前上升擦邊延續原有向前速度，放手可按原來煞車 |
| BEFORE / AFTER EVIDENCE | r6d/early/play.mp4 → r7/early/play.mp4 及兩邊 latefilm/play.mp4。r6d/duo-step-18865-48/result.png → r7/duo-high/result.png。r7/parade/stop-20.png 與 r7/early/stop-20.png 對照夾尾 |
| TEST RESULTS | 原生 66 組、81 PASS 訊息、Node 41 個。20 種起跳收手組合、空中煞車預測誤差 2.7 cm。沿用原手勢的 WebKit Duo 10 尺寸成功。r7/hero 連跳 24 次、齊章早 5.08 秒，r7/miss 差 13 cm 仍靠三章早 1.50 秒，r7/late 遲 2.12 秒 |
| PERFORMANCE COMPARISON | 新增九段短聲共約 7.7 秒，重用音效播放器。尚需完整配樂及遊戲幀時量度 |
| QUALITY SCORE CHANGES | 音效與回饋 78 → 82（主觀）。早到及遲到兩次可聽到壓力變化。手提裝置音量平衡未驗 |
| REGRESSIONS | 第一個聲音測試 PASS 後仍有資源錯誤，等混音結束重跑通過。r7/parade 無視提示在第 21 跳跌回下層，未加自動補救。初試 0.25、0.33 弧度仍拿到足夠郵章，未能證明漏章畫面 |
| REMAINING ISSUES | 第一眼不知道下半程為何追船。真實漏章與音量待補 |
| NEXT PRIORITY | 入場說清目標、保留中段驚喜，跨瀏覽器完整對比 |
| VERDICT | PARTIAL PASS |

## ROUND 8–8A · 11:01–11:32 UTC

| 欄位 | 結果 |
|---|---|
| CURRENT PHASE | SPECIFY → IMPLEMENT → VERIFY → REVIEW → ITERATE |
| CURRENT COMMIT / VERSION | 7af9c4e 加本機 tree 20b0b25 → 2b3cd72 |
| OBJECTIVE | Q48、Q46。由入口到追船有因果，真正失手也看得明 |
| ACTUAL IMPROVEMENTS | 同一艘會動的飛船在扉頁等玩家。把第一跳、集章加時和終點關聯起來。吊艙移離橋塔，直屏避開控制列。入場後先隱藏飛船，直到第 18 站起跳才真正計時 |
| BEFORE / AFTER EVIDENCE | r0/views、r8/views、r8a/views 的 594-night、951-intro、390-intro。r8a/titles 有 9 個尺寸。r8a/mail-miss-webkit/stop-3.png 看只取一枚。r8a/gold 和 late 均為交付入口實跑 |
| TEST RESULTS | 原生 66 組、81 個標記、41 個 Node。兩引擎漏章和逾時收起均通過。22 項 Web 工作完成，含兩引擎票頁、結算、重播、五跳、隔離儲存，以及中斷、19 尺寸續玩、29 鏡位及載入。另有 70 組紙藝定格、48 次原地跳及 168 組人體量度。Chromium 齊章早 5.08 秒，WebKit 齊章早 4.82 秒及 1.52 秒，練習遲 2.12 秒 |
| PERFORMANCE COMPARISON | 錄影不是計分跑。第一次 R8A WebKit 快跑在第 9 站結束，前段 22 次提交超過 50 ms，開場 5.055 秒，不能直接與完整不錄影的樣本比較。沒有改畫質 |
| QUALITY SCORE CHANGES | 新手 71 → 75（主觀）。開場可見這局追趕甚麼，不用先找暫停選單。真實留存未驗 |
| REGRESSIONS | R8 吊艙與橋塔相接已改。核對錄音發現舊合成器遺漏開始延遲，按 PCM 長度重配，20 段 H.264 視像流雜湊不變。實跑在旋轉唱盤靠琴側可失手，844 × 390 暫停切開錄音帶名稱 |
| REMAINING ISSUES | 近側對準、名稱換行、最終幀時與外部驗收 |
| NEXT PRIORITY | Q49–50。保留真實失誤成本，改善對準參考和文字分行 |
| VERDICT | PARTIAL PASS |

## ROUND 9 · 揀準白鍵，睇清楚分段名 · 11:24–11:36 UTC

| 項目 | 內容 |
|---|---|
| CURRENT PHASE | VERIFY → REVIEW |
| CURRENT COMMIT / VERSION | 7af9c4e · 本機 tree 2b3cd72 → 52ad6e7 |
| OBJECTIVE | Q49–50。處理唱盤近側起跳及錄音帶名稱在小屏拆行 |
| ACTUAL IMPROVEMENTS | 對準時按腳下黑膠的轉動方向選白鍵，跨到木邊保留中線。目標不隨等待轉鏡。暫停紀錄的站名保持完整 |
| BEFORE / AFTER EVIDENCE | r8a/arc-steady → arc-final，outer-control → outer-final，r8a/first/pause.png → r9/first/pause.png。弧線測試為原生固定起跑，實際玩家成功率未量度 |
| TEST RESULTS | 178 → 198/200，當中 13–15 步 67 → 75/75。外圈 399 → 408/432。逐一起點沒有失去原先成功的跳法。機頂 45/45。844 × 390 拆行由失敗到四個尺寸皆成功。原生 66 組、81 個標記及 41 個 Node，另有兩個刻意損壞設定檔的預期錯誤 |
| PERFORMANCE COMPARISON | 不改角色速度、唱盤速度和畫質。整局數值待最終版本重測 |
| QUALITY SCORE CHANGES | 暫不調整。固定起跳的改善不等於真人感到更順 |
| REGRESSIONS | 首個量測重設時鐘引入不實際的瞬時轉速，已剔除。固定移向前方影響深撞，第一版外圈亦失去 9 個舊解。兩案均已棄用。原生新增測例後超過 1300 步，該次缺 PASS 判失敗。增至 2300 步，保留結尾檢查 |
| REMAINING ISSUES | 近側短助跑仍有兩組未到，保留失手代價。獨立覆核同意此增量並指出轉盤選路時的偏量可能過期，對整局和實機沒有作驗收 |
| NEXT PRIORITY | Q51 風扇改回白鍵，然後由交付版重新起跑 |
| VERDICT | PARTIAL PASS |

## ROUND 9B · 唱盤上改變主意 · 11:42–11:49 UTC

| 項目 | 內容 |
|---|---|
| CURRENT PHASE | REVIEW → ITERATE → VERIFY |
| CURRENT COMMIT / VERSION | 7af9c4e · 本機 tree 52ad6e7 → 366f451 |
| OBJECTIVE | Q51 原地揀風扇，等半圈，再揀主線時反映實際轉到的位置 |
| ACTUAL IMPROVEMENTS | 站穩時按返主線會即刻望向正確的白鍵。等候不轉鏡，起跳後不改參考點，主線教學跟主動對準仍分開 |
| BEFORE / AFTER EVIDENCE | fan-old 及 fan-new 的 record 和 ch。真正按兩個頁面掣。QA 固定第 160、300 步，同一步比較切回與再按「對準」時的目標朝向。未等攝影機平滑過渡，不把定格圖當成最終鏡頭角度 |
| TEST RESULTS | r9/fan-return-red → fan-return，r9b/native/turntable 三次改路再起跳成功。WebKit 27.2 及 Chromium 160 兩個位置的額外轉向由 8.02° 和 6.29° 均變為 0°。原生 66 組及 Node 41 組通過。R9 封存 Web 24 項通過。另比對 R8A 與 R9 相同起步，兩引擎由落空變踏穩白鍵 |
| PERFORMANCE COMPARISON | 逐幀停錶只看朝向和落腳。其後開始整場配對，版本提前發現遮擋，留作診斷 |
| QUALITY SCORE CHANGES | 不調整，仍有出發視線問題 |
| REGRESSIONS | 對準後 4 個物理步，原舊兩種方向均可見一大片鋼青色柱身，舊版碰撞射線未能發現 |
| REMAINING ISSUES | 對準後起跳前角色可完全被遮，見 keys-old、keys-new 第 24 幀 |
| NEXT PRIORITY | Q52 從真實模型檢查第 13 站柱身，保持落地物理不變 |
| VERDICT | PARTIAL PASS |

## ROUND 10 · 先要望到，先有得跳 · 11:49–11:59 UTC

| 項目 | 內容 |
|---|---|
| CURRENT PHASE | DISCOVER → SPECIFY → IMPLEMENT → REVIEW |
| CURRENT COMMIT / VERSION | 7af9c4e · 366f451 → 7122d2e（遊戲及匯出），78a38fe（一次測試標記修正） |
| OBJECTIVE | Q52 解決唱盤出發時繫纜柱橫擋在人物前面，保留原本的平台和穿過柱下通道的路線 |
| ACTUAL IMPROVEMENTS | 視線查詢會避開柱身和底座。從原本著色圓柱尺寸取得鏡頭用輪廓，沒有增加畫面物件、角色碰撞、牽引力或暗中轉向。柱頂高度不改 |
| BEFORE / AFTER EVIDENCE | keys-new/record 與 keys-clear/record 第 24、39 步，另有 chrome 同一組。鏡頭角度、腳位、時間相同，實際距離因避讓改變。第 47、59、84、125 步看飛行及落腳 |
| TEST RESULTS | 原生 96/639 條人物視線穿柱 → 0/639，6,480 個原視角再計入裝飾區域，9 站轉鏡、近中遠、落腳和下方通道通過。兩瀏覽器各 126 個物理步，位置、朝向、接觸及時間 trace 完全相等。最新原生 66 組、82 個 PASS 標記、41 個 Node 通過。Sol 唯讀獨立覆核 Q51–52 無新增阻塞，只覆核本次增量 |
| PERFORMANCE COMPARISON | 使用既有掃掠及射線查詢，包含額外柱身輪廓。R9B 期間亦有其他測試，數據僅診斷。R10 整局需分開重測 |
| QUALITY SCORE CHANGES | 空間層次 76 → 79（主觀）。對準白鍵前不再需要猜人物位置，仍可能有其他未檢查視角 |
| REGRESSIONS | 首次全套執行，腳本要求整行相等但預期文字漏了末段樣本數。該次退出 1 記失敗，按原報告把「639 sight lines」完整納入預期，沒有改成模糊檢查。完整重跑退出 0 |
| REMAINING ISSUES | 正式版旅程、兩瀏覽器驗證、獨立效能重測、實機及真人意見 |
| NEXT PRIORITY | 同一交付版跑快、慢、漏章、重開、背景及存檔，對照完整幀距和交付清單 |
| VERDICT | PARTIAL PASS |

## ROUND 10B → 11Q · 低位唔應該靠撞彩 · 11:59–12:27 UTC

| 項目 | 內容 |
|---|---|
| CURRENT PHASE | VERIFY → DISCOVER → SPECIFY → PLAN → ITERATE |
| CURRENT COMMIT / VERSION | 7af9c4e · 7122d2e / 78a38fe → 93701cf → 1e90907 |
| OBJECTIVE | 先驗 Q52 全程，調查電子琴跳得短時的真正落腳點，為 Q53–56 建立一個可複現的近鏡頭起跳 |
| ACTUAL IMPROVEMENTS | 第 13 站柱身修正後，兩個瀏覽器可由唱盤去白鍵。踩到鏡頭扶架亦可以經鏡頭返回頂部。查出左方腳位停低再起跳會碰到框，不能以站號判定已經登上頂面 |
| BEFORE / AFTER EVIDENCE | r10/hero 及 full 停在相機。actual-corner、actual-hints 用實際腳位分開驗固定兩跳和依足提示再跳。r10/climb-* 同一角度延遲進場，r11p/delay-red 改用 36 步等候重現 |
| TEST RESULTS | R10 Web 25 項。正常版早到、遲到和集齊四章均有整局證據。8 條故事路線中 3 條未過嚴格斷言，兩條停在第 10 站，一條本應只錯過黃格但亦漏掉郵章。原始腳位固定兩跳 4/8，跟當下提示 8/8。首輪試驗 192 條路線，較遠的導向救回一跳但妨礙下一跳，0.60 版保住 48/50 總數卻令本來成功的兩條失手，未採用 |
| PERFORMANCE COMPARISON | 定位與固定物理步試驗不可用來比較流暢度。未以這輪錄影或其他並行測試計算效能 |
| QUALITY SCORE CHANGES | 不調整。可行不等於容易了解，必須驗證不同角度和等待時間 |
| REGRESSIONS | 原本只測到達即跳，未測落腳後接觸穩定的變化。相紙測試初稿亦未在練習前解鎖章節，補足前置條件並斷言練習真的開始 |
| REMAINING ISSUES | 角色起跳後的前框擦碰，直屏相紙演出邊緣，重播切換與下載 |
| NEXT PRIORITY | 只改近鏡框的手動導向，加入真實最高姿勢留影，重測 50 條、兩個瀏覽器和滑板 |
| VERDICT | PARTIAL PASS |

## ROUND 11 · 相機影低玩家自己嗰一跳 · 12:27–12:37 UTC

| 項目 | 內容 |
|---|---|
| CURRENT PHASE | IMPLEMENT → VERIFY → REVIEW |
| CURRENT COMMIT / VERSION | 7af9c4e · 1e90907 → 7d952eb |
| OBJECTIVE | Q53–56。讓停下來或經下層上機頂的玩家都得到新驚喜，並保留連跳玩家的飛行演出 |
| ACTUAL IMPROVEMENTS | 沿用重播姿勢，留住本局首次正確跳上機頂的騰空最高取樣。相機會吐相紙，短快門提示，已有飛行表演時不疊加。可在暫停與終點轉角度、儲存 640 × 800 本機相片。近框時只把對準點往前移最多 11 cm，碰撞、跳速和其他站不變 |
| BEFORE / AFTER EVIDENCE | r10/postcard-red 的 951-top → r11/postcard-webkit 的 951-top。同一出發腳位和操作，修正導向後落腳略有差別。r11q/postcard-webkit 的 390-top 有裁切，按直屏相機視野調整演出位置。r11/hero/stop-10 為正常版直接跳上，未使用定位工具 |
| TEST RESULTS | 原生 67 組、83 個 PASS，Node 41 項。5 個腳位 × 10 力度 50/50，可在三跳內上頂。三個腳位各即跳、等 36 步、等 60 步，兩跳及去滑板。兩瀏覽器各三角色尺寸實際操作及 PNG。故事測試 7/8，WebKit 57.67 秒整局、零跌、齊章早 4.83 秒，Chromium 早 5.08 秒。另有三章錯過黃格 13 cm 的完整路線 |
| PERFORMANCE COMPARISON | 只在查看時繪製相紙，用原本姿勢樣本，遊玩中不讀回像素。此輪以實拍驗動作，正式幀時留待同版獨立量度 |
| QUALITY SCORE CHANGES | 內容與重玩 84 → 86（主觀）。中段失手後仍有一張屬於該局的照片。未驗真人會否再玩 |
| REGRESSIONS | 一場 WebKit 六跳練習在 22 → 23 失手。Sol 發現圖形失效時外層先截斷事件，相片未關，以及高位二段跳可能失去資格，均在此版重現 |
| REMAINING ISSUES | 兩個錯誤仍在。分開複核練習、錄影中斷和聲畫 |
| NEXT PRIORITY | Q57–59。依原場景及失敗證據修正，從正常版再跑第 10 站至衝線 |
| VERDICT | PARTIAL PASS |

## ROUND 11A · 中斷與第二跳 · 12:37–12:59 UTC

| 項目 | 內容 |
|---|---|
| CURRENT PHASE | REVIEW → ITERATE → VERIFY |
| CURRENT COMMIT / VERSION | 7af9c4e · 7d952eb → 052e0ce |
| OBJECTIVE | Q57–59。修復圖形中斷和二段跳留影。以畫面及實際遊戲聲檢查精華的聲畫同步。 |
| ACTUAL IMPROVEMENTS | 外殼截斷 WebGL 中斷事件前先關閉重播，清走舊相片和錄影。二段跳用首次離地判斷是否從機頂以下出發，推進及影片標題繼續用最後一次。舊相片和未完成回呼不能再出現。 |
| BEFORE / AFTER EVIDENCE | r11/context-red.log、items-red.log → r11a/postcard-webkit.log、postcard-chromium.log、items-green.log 和 record-loss-*.log。相片仍有兩個角度，回到復原畫面時重播已關及畫布 1 × 1。遊玩中不做畫面讀回。 |
| TEST RESULTS | 68 組原生 84 個 PASS、41 項 Node。Web 24/25，首次 WebKit 模擬阻塞 .pck 後逾時，獨立再跑兩次均成功。留影驗證 4/4。旅程首輪 6/8，再跑 1/2。Chrome 59.37 秒、24 跳零跌、四章早 4.68 秒。WebKit 兩趟在紙盒後跌下，一趟在相機卡於低位。 |
| PERFORMANCE COMPARISON | 本機 Chrome 同一局影片有 22 個畫格錨點，時間偏差的中位絕對偏差 13 ms。核對 24 次起跳波形和匯出檔。錄影成本未當作遊玩速度。 |
| QUALITY SCORE CHANGES | 不調整。中斷、道具及聲畫證據限制了錯報，未量到手機體感。 |
| REGRESSIONS | 紙盒兩次到唔到第 18 站。另一趟沒有跟從相機低位提示。保留所有首輪記錄，未將重跑補入首輪分數。 |
| REMAINING ISSUES | 16 → 17 → 18 的第一步方向異常。WebKit 先前啟動逾時原因未明。測試合成中斷事件，沒有重設顯示晶片。 |
| NEXT PRIORITY | 先用真實起跳方向及相鄰站接觸查明是否需要改紙盒。 |
| VERDICT | PARTIAL PASS |

## ROUND 12 → 12H · 否決兩個紙盒版本 · 12:59–13:13 UTC

| 項目 | 內容 |
|---|---|
| CURRENT PHASE | AUDIT → SPECIFY → IMPLEMENT → VERIFY → ITERATE |
| CURRENT COMMIT / VERSION | 7af9c4e · 052e0ce → 65b0c08 → 47ac9ec |
| OBJECTIVE | Q60–61。查明紙盒面朝上起跳卻滑下、甚至整個人被推出去的原因，保留斜面難度和原有失手。 |
| ACTUAL IMPROVEMENTS | 同一路線第 14 步按跳後，速度要求向上，實際腳掌卻跌低 0.2075 m，向前彈 0.5988 m。第一試用齊八面三角網格，第二試用兩個封閉半柱，兩版都不採用。 |
| BEFORE / AFTER EVIDENCE | r11a/desk-trace.log 和 desk-red.log 對 r12p/desk-first.log。parcel-old 和 parcel-new 按同一輸入重現。第二版見 r12p/halves-red.log 和 ridge-halves.log。保留兩個被否決的源碼快照與對照。 |
| TEST RESULTS | 全網格 112/112，可是原生第 53 個 PASS 後 landing_edges.gd 失敗。兩個側擦本應跌下卻都站住。半柱通過窄案例，更廣的 1,458 組中仍有 138 組水平突進，最長一步 1.166 m。舊版 159 組，最遠一步 1.227 m。這些是掃描次數，不能解讀成玩家跌落率。 |
| PERFORMANCE COMPARISON | 兩個方案都在實際動作的門檻失敗。無理由以瀏覽器 25+4 項通過或平均幀率採用。 |
| QUALITY SCORE CHANGES | 不加分。第一版破壞原有側跌。第二版只移動了故障位置。 |
| REGRESSIONS | 斜面底角的支撐範圍、細縫附近的中線彈射。斜摺原型亦有某些側邊時得時唔得。 |
| REMAINING ISSUES | 需要一個外觀及可站範圍都能解釋的邊。不能以角色離地後強拉位置解決。 |
| NEXT PRIORITY | 測試保留斜度而摺回最外薄邊，兩邊每毫米比對落腳點與預告。 |
| VERDICT | FAIL |

## ROUND 12A · 過枱嘅一腳 · 13:13–13:26 UTC

| 項目 | 內容 |
|---|---|
| CURRENT PHASE | SPECIFY → IMPLEMENT → VERIFY → REVIEW → VERIFY |
| CURRENT COMMIT / VERSION | 7af9c4e · 47ac9ec → f92dec6 |
| OBJECTIVE | Q60、60a、61、61a。從紙盒起跳應離地，兩邊超出支撐仍然跌。廣域結論只採用能對回同一份程式的獨立結果。 |
| ACTUAL IMPROVEMENTS | 保留三角盒斜度、頂部與闊度。外面 5.4 cm 用有色軟封條，盒身在封條內沿垂直摺回，一個閉合靜態面。沒有更改全域物理、空中修正、助跑或書籤。第 14 步起跳由下沉 20.7 cm 變上升 10.5 cm。 |
| BEFORE / AFTER EVIDENCE | parcel-old 對 parcel-actual，WebKit 及 Chrome 第 14、15 步同起點、輸入及朝向。parcel-A/film 與 parcel-C/film-checked 的 103 對原畫，每趟前 255 個物理樣本各自與先前的對照逐一吻合。Parcel.mp4，8.20 秒，四分一速無聲。 |
| TEST RESULTS | 69 組原生 87 個 PASS、Node 41 項。f92dec6 獨立匯出並覆核 398 個來源檔。112/112 上枱，保留舊 107 次及救回 5 次。1,458 組 25,840 步，最遠一步 0.108 m，沒有異常突進。18 個剖面共 1,368 點，預測全部符合，切換點為離中線 1,380 與 1,381 mm 間。包含以角色腳掌承托的距離。 |
| PERFORMANCE COMPARISON | 這段慢鏡刻意控制物理步進，不能量 FPS。獨立正式測試取用同一份遊戲匯出。 |
| QUALITY SCORE CHANGES | 操作與反應 83 → 85（主觀）。玩家在同一位置再次起跳的結果有跡可循。沒有將掃描當成真實玩家成功率。 |
| REGRESSIONS | 半柱版仍有邊沿異常。正式版首次錄影時比較器指向已否決的全網格，保留該次失敗。修正路徑後按正式參照重新錄製及比較。Sol 指出早期 r12p 標記混合，已由 r12a 重跑並覆核。 |
| REMAINING ISSUES | 封口邊有視覺與可走面差別。這個判定限指定推幅及格點。無實體 iPhone 或真人結果。 |
| NEXT PRIORITY | 從本機試玩包測每站及失手，執行 Web 存檔、效能和交付回歸。 |
| VERDICT | PASS |

## ROUND 12B · 重跑全程，追到一次假相片 · 13:26–13:43 UTC

| 項目 | 內容 |
|---|---|
| CURRENT PHASE | VERIFY → AUDIT → SPECIFY |
| CURRENT COMMIT / VERSION | 7af9c4e · f92dec6 |
| OBJECTIVE | 正常 Web 匯出由頭到尾，收齊四個章、追尾班船，跳短亦識自救。 |
| ACTUAL IMPROVEMENTS | 錄低一局 24 跳零跌，四章齊，飛船早 5.08 秒。另一局通關後可打開第 10 站的本局相片，下載正側兩個角度，再看原來的衝線。沒有在這輪改遊戲。 |
| BEFORE / AFTER EVIDENCE | r12a/hero-ch、gold、early、latefilm、miss。r12a/full 在第 10 站摺架仍瞄準滑板，rescue-ch/rescue-lens.png 在高鏡框派相。 |
| TEST RESULTS | 初次旅程 7/8，full-b 另一次成功早 1.27 秒。screen12a 25/25，prints12a 4/4。練習一次早 0.15 秒、一次遲 2.27 秒，錯過黃格 13 cm 仍能以三章早 1.50 秒到。 |
| PERFORMANCE COMPARISON | 精華 30.32 秒，22 個落腳影格對時，絕對中位差 15 ms。另核對起跳原聲及重編碼。這是對時資料。 |
| QUALITY SCORE CHANGES | 不調整。相機仍有未被 50 組舊測試覆蓋的實際腳位。 |
| REGRESSIONS | 第一次自救腳本誤用頁面沒有的 process。修正後救回實跑兩次卡住。WebKit 另一次鬆桿跌回街，Chromium 一次未上機身已經有相。 |
| REMAINING ISSUES | 須分清低位、前鏡框和機頂，保留舊版失手。 |
| NEXT PRIORITY | 核對四個實際站位、腳掌、助跑以及由低位再到滑板的成功條件。 |
| VERDICT | PARTIAL PASS |

## ROUND 13 → 13A · 扶住鏡框未等於企穩 · 13:43–13:53 UTC

| 項目 | 內容 |
|---|---|
| CURRENT PHASE | AUDIT → SPECIFY → IMPLEMENT → VERIFY → REVIEW |
| CURRENT COMMIT / VERSION | 7af9c4e · f92dec6 → 298dbd0 |
| OBJECTIVE | Q62、Q62a、Q63。錯過原本直跳時不應過早送相，踏上機身後亦不應被細小快門板卡住。 |
| ACTUAL IMPROVEMENTS | 以機身前緣和一隻腳的半徑分開高鏡框。提示半空放手。補回第二跳才有相。只在機身承托的窄高度範圍，遇到同一機身的淺縫，抬腳後前方及腳下仍然足夠才跨過去。 |
| BEFORE / AFTER EVIDENCE | q62-initial/lens-red、sides-red，r13/high-front、skate-trace。兩個距離 0.12 mm 的真實落腳朝滑板助跑，一個失速。r13/sole-a-175 對 guard-new，再收窄到 sole-b-175 和 guard-b。 |
| TEST RESULTS | 132 個低位組合，三跳內到真正機頂 90 → 128。機頂 175 條路線 163 → 175，保留舊有成功。308 個方向的靜止測試無漂移。R13A 原生在 camera_postcard.gd 失敗，沒有改測試。 |
| PERFORMANCE COMPARISON | 沒有以固定物理步進推論瀏覽器速度。 |
| QUALITY SCORE CHANGES | 不調整。找到避免失速的方式，仍有待重測的邊緣。 |
| REGRESSIONS | 第一版跨步會影響一次鏡頭移動，已拒絕。收窄後 84 組非機頂結果不變。第 75 組全速直衝會早一步離邊，按跳成功範圍由第 22–27 步變成第 12–21 步，遲跳仍可跌向風扇。 |
| REMAINING ISSUES | R13A 第一行提示漏寫目的地，舊原生檢查在低位失敗。四個低位組合仍未三跳內上頂。 |
| NEXT PRIORITY | 補回「鏡頭頂」，從獨立目錄在本機包及正常瀏覽器複驗。 |
| VERDICT | FAIL |

## ROUND 13B · 由摺架跳到滑板 · 2026-12-19 13:53–14:25 UTC

| 項目 | 內容 |
|---|---|
| CURRENT PHASE | ITERATE → VERIFY → REVIEW |
| CURRENT COMMIT / VERSION | 7af9c4e · 298dbd0 → a5edc44 |
| OBJECTIVE | 補回 R13A 遺漏的目的地，確認低位仍有一條靠普通跳可走完的路。 |
| ACTUAL IMPROVEMENTS | 在摺架提示鏡頭頂和半空收桿。正常 Web 匯出從街口到相機，先跳短，收桿，第二次向機身跳，再跳滑板，最後追到飛船。沒有送上去。 |
| BEFORE / AFTER EVIDENCE | camera-old 和 camera-b 兩個引擎的 lens 及 board 同步數對照。Recovery.mp4 當時保留在 r13b。兩次練習原速的最後一跳在 LastJump.mp4。 |
| TEST RESULTS | 原生 70 組 90 個 PASS，Node 41。獨立抽取的 399 個檔案一致。8 場正常操作、兩場經摺架的 26 跳和一場縮短等候的練習。25 組網頁檢查分批完成，另有四組相片驗證。兩次中斷保留原始日誌。兩個引擎各完整 24 跳、零跌及四章。 |
| PERFORMANCE COMPARISON | 錄影和固定步不計作效能。 |
| QUALITY SCORE CHANGES | 關卡節奏 79 → 81（主觀）。失手後可以靠站穩再起跳，依然有角度限制。 |
| REGRESSIONS | 175 組滑板助跑全到，132 組低位有 128 組成功。4 組仍會卡住或落回低處。固定落點另外 50 組只有 49 組在三跳內真正上頂。早前只核對取樣數，不可計作全過。 |
| REMAINING ISSUES | 差一點與剛趕上都聽到相同登頂音。未驗真機。 |
| NEXT PRIORITY | Q64–66 複驗偏側、重新落腳和壓線兩個結果。 |
| VERDICT | PARTIAL PASS |

## ROUND 14 → 14E · 在鏡框上停一停 · 2026-12-19 至 20 UTC

| 項目 | 內容 |
|---|---|
| CURRENT PHASE | DISCOVER → AUDIT → SPECIFY → VERIFY → ITERATE |
| CURRENT COMMIT / VERSION | 7af9c4e · a5edc44 對照，選用 R14E。實作收錄於 c43e66e。 |
| OBJECTIVE | Q64–66。把送相誤判和真正到達機頂分開。找出提示閃動和反覆落地的實際接觸，核對壓線兩局。 |
| ACTUAL IMPROVEMENTS | 只在外側移動主動對準的參考點，最多七厘米。第十站已經企定而且失去地面、零移動、沒有起跳、拉動或重設時，再用一個正常重力步查碰撞。沒有擴大鞋底或承托。支撐以物理接觸為準，免受姿勢動畫收腳影響。 |
| BEFORE / AFTER EVIDENCE | r14/still-2-red → e-idle 與 slant-red-probe → slant-green-probe。原地兩秒由 60 步離地、61 次接觸，變成零步離地、1 次接觸，漂移 0。相片留到第二跳。LastJump.mp4 的遲 0.03 秒和早 0.58 秒是 R13B 兩場六跳零跌，縮短等候，保留實際操作差異。 |
| TEST RESULTS | r14/sides-truth.log。50 組原版 R11 實際 39 組，R13B 49 組，14E 50 組，兩跳內全到。132 組中 128 組上頂，原 128 組及四條建議輸入全部保留。擴充的 288 組由 278 增至 285，240 組由 234 增至 238，都沒有懸空出相或靜止不穩。 |
| PERFORMANCE COMPARISON | 以 60 Hz 固定步複現，不評效能。 |
| QUALITY SCORE CHANGES | 不另打分。屬有限度接觸修正。 |
| REGRESSIONS | 288 組增加十個、失去 81、89、257 三個舊成功。240 組增加六個、失去 96、123 兩個舊成功。兩套各有一個起點高度相差 0.546 mm，平面位置相同。132 組第一下站穩 88 → 87，最終四個失敗不變。不能作為一般玩家勝率。 |
| REMAINING ISSUES | 接近突邊仍有難度。`changeAim64` 批次早期未正確傳遞失敗，實際試驗結果以獨立子程序碼、PASS 和錯誤掃描為準。 |
| NEXT PRIORITY | 從同一封存候選重測，確認正式版亦可收桿、自救及趕船。 |
| VERDICT | PARTIAL PASS |

## ROUND 15 · 趕上尾班船 · 2026-12-20 UTC

| 項目 | 內容 |
|---|---|
| CURRENT PHASE | IMPLEMENT → VERIFY → REVIEW → ITERATE |
| CURRENT COMMIT / VERSION | 7af9c4e → c43e66e。本機凍結的遊戲、Web、資產及音效一致。後補票面測試及交付紀錄。 |
| OBJECTIVE | Q63–68。跳短仍然可以自己救回、真正在機身上才留相。最後一跳由聲音和登船票交代趕唔趕得切。保留齊章與趕船的分別。 |
| ACTUAL IMPROVEMENTS | 原來趕上或錯過都播登頂聲。現按本局結果分為登船、遲到、齊章金旗三段原聲。無追船用原聲，靜音仍靜音。船票列明早遲、秒數或正好準時，配合圖案，下一局會清空。追船時間、錯過仍然登頂和存檔條件不變。 |
| BEFORE / AFTER EVIDENCE | R13B LastJump.mp4 → R15 Dock.mp4。舊版兩次同聲，新版六跳零跌分別遲 0.48 和早 0.50 秒。另見 r15/arrival-red → arrival-webkit 的 594 橫屏、r13b/hero → r15/hero 的金旗，以及 Recovery.mp4 的兩跳自救。舊版遲 0.03 秒僅屬舊局。 |
| TEST RESULTS | 72 組原生共 94 個完成標記及 41 項 Node，封存版重跑。正常版八場揭示不同結果，另有 WebKit、Chrome 各 26 跳自救登頂。兩引擎各八個票面尺寸、三個相片尺寸。獨立 Sol 複核 Q63–68 為 Approved with minor notes。 |
| PERFORMANCE COMPARISON | 有錄影、固定步及測試跳站均不計作整局效能，見同一候選的下表。 |
| QUALITY SCORE CHANGES | UI／UX 81 → 83，音效與回饋 82 → 84（主觀）。票面在靜音下仍可讀出勝負。開聲可以聽到三段不同收結。未做真人辨識率測試。 |
| REGRESSIONS | 第一次縮短鋁梯等待仍遲 0.32 秒。WebKit 三次走位與 Chrome 一次連跳未符全套目標。原始記錄保留。50 組低位全過，132 組落腳仍有四個未能三跳內上頂。外側取樣有五個舊成功走位未能保留，詳見 R14。 |
| REMAINING ISSUES | 精細操作仍可落回摺架。離線重播沒有聲音。真機發熱、觸控、輔助科技、多人盲聽及新玩家觀察未驗。 |
| NEXT PRIORITY | 只完成本機交付及同畫質量度，保留人工試玩節點。 |
| VERDICT | PARTIAL PASS |

## ROUND 15 · 本機驗收收尾 · 2026-12-20 UTC

| 項目 | 內容 |
|---|---|
| CURRENT PHASE | VERIFY → REVIEW → 人工試玩節點 |
| CURRENT COMMIT / VERSION | 7af9c4e → c43e66e。最終交付樹另記在 final/tree.txt。遊戲與標準 Web 包維持凍結版本。 |
| OBJECTIVE | Q11–14。完成同畫質實跑，核實畫面、交接和還原，保留所有失手、未完成與超出預算的項目。 |
| ACTUAL IMPROVEMENTS | 按下跳躍到收到遊戲回報所需時間明顯縮短。前四區的連跳、印章、相片和最後追船可從同一局影片查看。補回整組道具 HUD 的測試隔離，沒有降低畫質。現有試玩包不含跳站工具。 |
| BEFORE / AFTER EVIDENCE | 原版 r0/web 對 play/web。同一台 Mac 的 951 × 585、DPR 3、實際繪圖 1337 × 822、4× MSAA。比較頁 index.html 有 19 組實機程式截圖，原速精華 OnlyJump.mp4，另有紙盒起跳、相機自救及壓線片段。 |
| TEST RESULTS | 48 份限定網頁檢查逐份通過，含一次修正測試後複驗。全程共 20 次嘗試，17 次完成，原版兩次失手及新版一次工具中斷。共 7 對可比。離線手記在兩個瀏覽器和七種視窗通過。獨立覆核限於上述六項，本表為 SELF-REVIEW。 |
| PERFORMANCE COMPARISON | WebKit 3 對。平均 59.96 → 59.92 FPS，1% low 41.71 → 37.36 FPS，P95 18.0 → 18.0 ms，P99 19.0 → 21.0 ms，起跳回報 P95 35.0 → 17.0 ms。 Chromium 4 對。平均 59.99 → 60.00 FPS，1% low 53.66 → 53.73 FPS，P95 17.9 → 17.9 ms，P99 18.4 → 18.5 ms，起跳回報 P95 35.3 → 16.9 ms。 另有 12 次獨立冷啟動，WebKit 中位 2.62 → 2.66 秒，Chrome 3.18 → 3.25 秒。 |
| QUALITY SCORE CHANGES | 本次不按幀率或測試數量調分。已觀察的主觀變化列在 CURRENT_STATE.md，體感留待真人。 |
| REGRESSIONS | WebKit 1% low 下降 10.43%，實跑開局中位增加 10.99%，兩項相對預算未達標。移動 18–23 站 P95 18 → 20 ms、P99 22 → 28 ms，未能定位單一成因。Chrome 配對門檻符合，但某局入場達 27.46 秒，同局有 141.2 和 176.7 ms 長幀。未刪異常。另記相機外沿五個曾成功的失手走位。 |
| REMAINING ISSUES | 沒有實體 iPhone、長時熱測或五位受試者，Q14 為 UNVERIFIED。按鍵數值只量到遊戲回報，不能代替完整觸控顯示延遲。未達成全平台流暢度或發布驗收。 |
| NEXT PRIORITY | 停在本機人工試玩。保留測試表及未通過項目，沒有背景工作或自動發佈。 |
| VERDICT | PARTIAL PASS |

## R16 · 雨後金灣

| 項目 | 結果 |
| --- | --- |
| ROUND | R16 · 雨後金灣，Q69–71 |
| CURRENT PHASE | 本機實玩、覆核和交接。 |
| CURRENT COMMIT / VERSION | c027314dfea48944cfaeb851f099857404eebd2d 加本機改動，P6 Web 遊戲包 501969e48446。 |
| OBJECTIVE | 以 Ride the World 的近景質感、日照和遠景層次作參考，保持 OnlyJump 立體跳台和行動版全畫質。 |
| ACTUAL IMPROVEMENTS | 以實拍雲層、山體深度、海灣反光接通地平線。重做街樹和投影，加入窗框、雨痕、橋面細節。日夜反射涵蓋頭盔，增加帽邊、通風槽及背包扣件。保留原本的玩法及存檔。 |
| BEFORE / AFTER EVIDENCE | Harbour-WwVjM6jV 的 index.html 有 40 組運行畫面及兩段正常速度的無聲影片。原版錄影第 21 跳失手，新版錄影 24 跳完成。兩段均不計時比較。 |
| TEST RESULTS | 72 組原生回歸，94 個完成標記。另以實際圖形後端覆核路樹位置。P6 主支路 14,256 條視線無穿樹，四組背景檢查通過。試玩包另查 19 種視窗、油畫、日夜和續玩。兩個瀏覽器各 3 對完整實跑，12 局均 24 跳通關。 |
| PERFORMANCE COMPARISON | WebKit 27.2 中位 FPS 59.81 → 59.61，最慢 1% 32.02 → 28.01，P95 / P99 19 / 26 → 21 / 30 ms。Chrome 160 中位 FPS 60.00 → 59.99，最慢 1% 53.54 → 52.86，P95 / P99 17.9 / 18.5 → 17.8 / 18.4 ms。4× MSAA、1337 × 822、陰影及渲染設定不變。遊戲資料包增加 470,344 bytes。 |
| QUALITY SCORE CHANGES | 視角覆核可見街景、日落海灣與裝備層次改變。沒有玩家盲評，與參考作同等質感未確認，不調整主觀分數。 |
| REGRESSIONS | WebKit 最慢 1% 下降 12.52%，P99 增 4 ms，超過 25 ms 的間隔由 155 增至 291，當中新版有 227 個在最後六站。四組平移突變比基準多但仍低於門檻。全局入場中位 WebKit 3.82 → 4.45 秒、Chrome 3.78 → 5.40 秒。額外 12 次獨立載入中位 WebKit 3.97 → 4.00 秒、Chrome 3.91 → 4.13 秒。兩種量度均保留。 |
| REMAINING ISSUES | 沒有實體 iPhone Safari、手機熱測或真人對照。WebKit 末段慢幀及 Chrome 啟動波動未解決。 |
| NEXT PRIORITY | 保留畫質，對照實機最後六跳及首次進入，確認最慢畫格的耗時來源。 |
| VERDICT | PARTIAL PASS |

## R17 · 海風洗衣街

Phase 0 重現尾段幀時間超標，基線同角度取景。Phase 1 選定 Q72–74。避免以一輪診斷替原生及正式 Web 驗收，未更動線上版本。

### 2026-12-24 · Q72–73 近景製作與第二輪

* 實際基線是 R16 本機樹。原封保留 R16 的 45 個變更。先對同一條 24 跳路線做全程 WebKit 重跑，然後驗證攝影用例只放在外置副本中。
* 首輪把車線對準實際六粒鈕，用兩張自繪透明紋樣處理茶几和洗衣機頂，並讓布篷最下面的七段下擺完整成弧。機門後的原創衣物圖案跟隨速遞員的動作時鐘。玻璃與車窗看同一張港灣反射圖。
* 實際觀察第一輪畫面後，改善偏黑的傘沿和仍像素色板的木板、毛巾及接人被單。沒有增加落腳判定或改動材質下面的碰撞面。
* 獨立 Sol 覆核指出機門玻璃比外框前凸，並要求直接測試重播的滾筒時鐘。加入機門深度的失敗測試，修正後原生通過。測試重播中和關閉後的秒數均通過。兩項均經再覆核，限程式及畫面，不含手機流暢度。
* 本機正式試玩包以 e1f9c0ba0f68 開頭，增量 164,112 bytes。攝影副本 23 個日夜機位的角色站位、高度、目標與方位一致。機位擷取不當作實玩及幀率證明。

### 2026-12-24 · Q74 實際遊戲與回歸

* 正式 WebKit 實玩錄影 24 跳，零跌落到 20.65 m。另備 24 秒原速片段，取首三跳和第 20 跳前至完結。獨立錄影不作計時。
* 原生測試 72 組、94 個預期標記，只有損壞存檔兩項已知故意診斷。7 組 Web 回歸通過，包含 19 個介面尺寸、日夜重開、道具提示、重播和匯出中斷。
* 0、6、12、18 站各一次轉鏡、行走及跳躍的繪製次數中位數 244、214、427、312，沒有新增程式連結。1337 × 822、4× MSAA、日光投影及後製全部保留。兩個尺寸的日夜轉鏡測試中，靜態突變均為 0，移動突變最高約 0.119%（413 / 347280）。
* 三對新程序啟動到按鈕就緒中位數，WebKit 4154 → 4057 ms，Chrome 4341 → 4342 ms。Chrome 三對完整路程平均 60.01 → 59.99 FPS、最慢 1% 52.69 → 52.61 FPS、P95 17.8 → 17.9 ms、P99 18.5 → 18.5 ms。
* 首輪正式計時保留非零退出碼。WebKit 一對在第 21 跳跌回皮喼、另一邊則停在古董相機下沿。兩側都沒有達到 24 跳條件。另以原本觸控、物理和成功條件補測，失敗紀錄仍在。
* 補測後共 12 場合資格、無跌落的 24 跳實跑，兩個瀏覽器各三對。WebKit 27.2 平均幀率的中位數 59.44 → 59.16 FPS，最慢 1% 25.92 → 22.60 FPS，P95 21 → 24 ms，P99 29 → 34 ms。超過 50 ms 共 7 / 12,682 → 15 / 12,703。新舊都未達最慢 1% 至少 35 FPS 的要求。Chrome 160 的三對則通過預算。
* 分段看，WebKit 超過 25 ms 的間隔在開頭 1 → 16，中段 80 → 108，最後六跳 280 → 245，終點 3 → 3。最後一對的最慢 1% 方向相反。尚無證據把整段差異歸因於新物料。不能以平均幀率或一次較好紀錄聲稱已更流暢。
* 額外驗證第 19 站，固定視窗和鏡頭輸入。12 組診斷中，21 個正常慢幀都與介面更新同一幀。單獨凍結倒數、單獨固定飛船位置及兩者固定分別錄到 5、31、3 個慢幀。原本的實時計分和飛船位置都保留。局部試驗不替代整局。
* 再以保持倒數、飛船、介面位置及大小的 12 次短測，比較原寫法、重用文字節點、局部 CSS 排版限制和兩項一起用。在相同 717 個間隔中超過 25 ms 的次數為 44、99、115、61。撤去全部候選，沒有調低畫質或降低介面更新頻率。
* R17 本機判定 PARTIAL PASS。Q72、Q73 指定畫面與測試通過，Q74 WebKit 最慢 1%、P95 及 P99 未達標。實體 iPhone 和人工驗收 NOT_RUN。下一步優先在實機同時量度轉鏡、跳躍和介面重繪，分開記錄前中段與最後六跳。未提交或發布。

## R18 · 2026-12-24

* 檢查乾淨 main、既有回歸、上輪失敗實驗及封存版本。完整 R17 正式匯出檔案雜湊吻合。兩次尾段實玩重現未達幀時間預算。接着在相同的第 19 站量度每次更新相對長幀的位置。延遲顯示沒有解決問題。

* 介面診斷的第一個飛船副本寬度多出 0.0000076 px，測試拒收。其後保留寬度檢查，把位移對齊 CSS 像素。第 19 站轉鏡 3 輪，各 717 個間隔，原版、只改飛船、只改數字、兩者一併修改分別有 80、61、16、10 個超過 25 ms。只作選擇實作的參考。
* 舊版缺少無障礙倒數，新增驗收先失敗。正式版本以數字列及等寬進度容器顯示 Godot 傳送的數值。原本提示可以原文回退。獨立覆核認為指定畫面和介面可接受，建議集中管理測試的參數位置，已補上欄位表及型別檢查。

### Q75 · 第 19 站的倒數

* 量度腳本由練習第 18 站起步，實際助跑到第 19 站。每次量度先停止移動，轉鏡、停留、再轉鏡。三對短程測試各跑三次，每版共 2,151 個有繪圖的間隔。兩邊倒數和飛船都有前進，畫面寬度及角色高度不變。
* 同步顯示的原版三組超過 25 ms 的次數為 54、116、109。R18 為 3、3、1。三對都有減少，符合預先訂下的三成目標。這個結論只限第 19 站轉鏡。錄影另外拍攝，核對 13.0、9.0、2.5 秒及飛船離開後的提示。
* 全程 WebKit 共 4 對皆成功 24 跳零跌落。最後六跳的大於 25 ms 比例由 767 / 4,226 降至 243 / 4,326，兩對全機負載較相近的樣本亦同方向。前四站長幀數同為 21。中段未改動其他顯示流程，不能把差額全歸因於這次改動。
* 全程的中位平均 58.38 → 59.34 FPS，最慢 1% 19.30 → 25.94 FPS，P95 28 → 19.5 ms，P99 37 → 32 ms，超過 50 ms 的比例由 0.377% 降至 0.107%。最慢 1% 及 P99 仍然超出原既定預算。

### Q76 · 全程跨瀏覽器確認

* 同一部 Mac 及相同的 1337 × 822、4× MSAA，WebKit 4 對與 Chrome 3 對共 14 場，全部 24 跳零跌落。固定助跑、轉鏡、觸控規則和既有成功條件，計時期間無 OnlyJump 錄影或其他測試。計時由相鄰有提交的瀏覽器畫面估算，不能代替實際面板呈現時間。
* WebKit 第 3 與第 4 對的全機負載較接近。尾段慢幀分別 237 → 90、227 → 88。第 1 與第 2 對的 R17 系統負載較高，全部保留。前後兩套各三組第 19 站測試，每套共九次獨立起跳，與全程樣本分開計。
* Chrome 平均 59.96 → 59.99 FPS，最慢 1% 49.31 → 51.99 FPS，P95 17.8 → 17.8 ms，P99 18.5 → 18.4 ms。起跳回報 P95 15.6 → 16.0 ms，進程 RSS 合計抽樣峰值中位數 1,148.72 → 1,133.06 MiB，單核心 CPU 41.92% → 42.74%。同時有其他工作，尤其 Chrome 的三對主機負載都有差異，視作相容性數據。
* 另開程序各三次，WebKit 就緒中位數由 4,958 到 4,660 ms，Chrome 由 4,308 到 4,270 ms。WebKit 前後各有一次超過五秒，R18 最慢為 8,466 ms。兩版各連結 237 個程式。沒有足夠樣本推斷啟動提速。
* R17 與 R18 的 291 個 PCK 路徑對應，64 個編譯腳本、20 個壓縮貼圖、28 個 shader 及兩個 shader 引用檔逐一雜湊相符。13 個 .scn 匯出檔雜湊有別。解壓後共 15,507,119 bytes，依每個場景的 node_ids 長度劃分，除編號陣列外所有位元組相符。
* WebKit 及 Chrome 的倒數測試均通過五種尺寸的 181 個數值，覆蓋轉個位、三秒衝刺、到時、暫停和文字回退。另有 9 組 Web 回歸及 41 項 Node 測試通過。實錄對照頁在四種尺寸核對畫面、圖表和影片。
* Godot 72 組原生測試通過，共 94 個成功標記。損壞存檔測試有兩行預期的解析錯誤，其他案例沒有意外錯誤。
* **PARTIAL PASS**。Q75 達標，Q76 的 WebKit 最慢 1% 及 P99 未達標。沒有配對的 iPhone Safari 實機通道，真機、發熱與人工驗收為 NOT_RUN。保留本機試玩包、錄影、數據及還原補丁，未提交或發佈。

## R19 · 2026-12-25

先核對 R18 工作樹及驗收包，建立外置隔離副本。全程首跑最慢 1% 略低於 35 FPS。首輪診斷顯示靜止連跳時遊戲可維持平穩幀時間，但數字會推動整張卡和飛船軌道。當前優先處理可見且重複出現的問題。

### Q77 · 固定儀表

* 先在舊版測試 0.0 → 0.1 米，m 字左移 5.824 px。沿用原字體的等寬數字，讓同一格容納兩位整數及一位小數，一般尺寸的剩餘距離標籤放在數字上方，短橫屏保留單行。不更動 HUD 回調、腳本、接觸目標或遊戲資料。
* 實際由第 18 站練習跳到 19，再按加速、方向桿及滑落起跳，原地跳三次。獨立重開練習三組，逐組記錄 239 個有繪圖的間隔。扣除初次量度，軌道及進度卡每組均由 39 次改闊變成 0 次。軌道每組最大與最小闊度之差由 7.047 變成 0 CSS px。兩邊各 717 筆讀數與 Godot 報出的兩個數值吻合。兩邊三組 P95 都是 18 ms，P99 都是 19 ms。
* 獨立錄像在第 19 站，16.4 → 17.6 米的卡闊舊版為 204.42 → 197.81，實作後固定 197.375 px。首站卡闊由 193.64 增至 195.56 px，m 字的位置維持不變。實錄和三組量度的輸入節奏不同，沒有混合計算。

### Q78 · 同日全程

* 兩個引擎各三對，12 場 288 跳，全部到頂，零跌落。固定 951 × 585，緩衝 1337 × 822、4× MSAA。WebKit 27.2 平均 59.99 → 59.95 FPS，最慢 1% 由 42.32 降至 38.88 FPS，P95 / P99 由 18 / 19 變成 18 / 20 ms。Chrome 160 兩版均為 60.00 FPS，最慢 1% 為 53.73 → 53.81 FPS。兩邊本機絕對和相對預算均通過，不能宣稱提速。
* 新程序各側三次。就緒時間中位數 WebKit 2641 → 2559 ms，Chrome 3290 → 3192 ms。首對 WebKit 分隔時間較長，其餘五對負載接近。實體 iPhone、熱量及觸控至屏幕實際顯示的延遲未驗。
* WebKit 超過 25 ms 的間隔有 29 / 50 → 31 / 52 落在首次觀察到新站後 120 ms 內。兩場獨立計時診斷分別有 14 / 24 及 9 / 24 個抵達間隔超過 25 ms，未混入全程配對。最後一場更新介面、提出存檔和道具提示的同步呼叫最長各為 5、1、3 ms。未識別 GPU 或持久寫入的耗時，不能判定原因。

### Q77 · 短橫屏複查

* R18 第 19 站在 594 × 368 及 844 × 390 已經分別蓋住搖桿上沿 24.48 及 2.48 px。初版固定高度計再擠低 3.75 px。新增同時顯示分支、檢查點及追逐倒數的測試，首輪在 594 × 368 量得重疊 28.23 px。
* 短觸控橫屏改用單行距離，收緊行距及邊距。實際跳到第 19 站的 WebKit 截圖兩處分別有 4.25 及 26.25 px 空隙。兩引擎各六個尺寸核對，Chrome 短橫屏正常及最後三秒倒數最少相隔 3.91 px。另用最後匯出在 594 × 368 再作三組連跳，717 次量度最少相隔 4.25 px。只驗證預設搖桿中心附近的操作。
* 951 × 585 配對和錄影採用加入短橫屏樣式前的匯出。兩次匯出的 30 個外部資源逐位元一致，HTML 僅增加高不超過 414 px 的觸控橫屏樣式。所有尺寸實拍已用最後匯出重跑。轉屏後的中斷測試改用繼續操作，本機啟動器改以實際就緒訊息決定檢查時間，原有失敗記錄保留。

## R20 · Q79–80 落地幀時間

已保留 R19 匯出與復原點。新測試先在原始記錄重現，當日首場落地間隔中位數 40.5 ms，前一幀為 16.5 ms。縮短至前八跳仍重現。正在用單一變項檢查瓶頸。

首個候選未通過可比場次，已撤走。候選修改與兩次嘗試獨立保存。第二輪改用可重現的首站分支按鈕作回歸，實際首站落地同步檢查文字及讀序。收緊量度腳本，任何桌面預算不達標均要回傳失敗。

### R20 第三輪覆核

* 六對全程均完成。WebKit 原本與候選落地額外時間 12 → 10.5 ms，最慢 1% 33.91 → 33.78 FPS，>50 ms 2 → 9 個。Q79 和 Q80 未達標。第 19 站隱藏分支後，候選的進度卡及追逐軌道右端水平移動 10.625 px。Chrome 大尺寸的返主線按鈕闊度減少了 0.296875 px。原始三次跳躍錄影兩版各只有 69 次變動，少於 120 次。保留記錄，延長至六跳。
* 追加八跳字型診斷，原版、指定本地港字、指定本地港字、原版的第 5 個有序樣本為 4、0、0、1 ms。只作選擇候選的參考。下一輪為最長標籤和 69 px 按鈕預留空間，保留追逐軌道寬度，使用原有本機中文字型作為動態提示的首選。重新匯出並量度，不混用舊版候選數字。

### R20 第四、五輪覆核

* WebKit 指定字型後，第四個候選最長文字推闊了按鈕行，78 個名稱與尺寸組合中 24 個超出位移規格。未降低檢查門檻。將目的地最小寬度由 175 增至 176 px，行內間距由 7 改為 5.5 px。最終匯出兩個引擎共 156 個名稱與尺寸組合，最小實測空隙 6.17 px。實際起點切換、返回，按鈕中心改變由 9.36–10.01 px 降至 0 px，卡闊變化由最多 7.95 px 降至 0 px。
* 用已解鎖的隔離練習資料，兩版各由第 18 站跳至第 22 站，兩次均零跌落。第 19 至 22 站之間，距離右緣、卡闊及進度條右端水平方向最大變化由 7.203125 變為 0 px。第 19 站另錄六跳，文字節點替換由 138 變為 0，新版有 138 次原位更新。594 × 368 實際連跳 717 次量度中，卡與搖桿最小空隙 5.25 px。
* 第三個候選 10.625 px 的差異來自固定資料的模擬切換，不能當作 R19 實跳的數字。實拍、介面輸入、全程量度均分開記錄。

### R20 本機驗收 · PARTIAL PASS

* Q81 PASS。真實開局與同位置來回選路、首站抵達時的目的地、尾段追逐和六個版面均通過。另通過 72 套 Godot 測試、41 項 Node 測試、12 套 Web 測試。存檔復原測試的兩次預期剖析錯誤另核對。
* Q79 FAIL。WebKit 首次顯示新站的額外幀時間中位數 11 → 10.5 ms，目標 ≤4 ms 兼減少三成。落地後 120 ms 內超過 25 ms 的間隔 47 / 591 → 47 / 582。全程第一對的整機 GPU 中位數 57% → 91%，另兩對為 54% → 55% 及 56% → 55%。高負載對保留。
* Q80 WebKit FAIL。未過 relative/ready。平均 59.92 → 59.93 FPS，最慢 1% 35.89 → 36.88 FPS，P95 18 → 18 ms，P99 21 → 21 ms，超過 25 ms 共 84 → 144 個，超過 50 ms 共 6 → 8 個。路線場次就緒 3190 → 3521 ms，獨立冷啟動 3329 → 3342 ms。
* Q80 Chrome PASS。平均 59.99 → 60.0 FPS，最慢 1% 52.79 → 53.03 FPS，P95 17.9 → 17.8 ms，P99 18.5 → 18.5 ms，超過 25 ms 共 3 → 2 個，超過 50 ms 共 0 → 0 個。路線場次就緒 3428 → 3560 ms，獨立冷啟動 3819 → 3757 ms。
* 最終版本採用 SELF-REVIEW。獨立意見只適用於早期候選，最後一次 Sol 覆核受用量限制。實體 iPhone Safari、發熱及人工驗收 NOT_RUN。主觀分數維持 UNVERIFIED。沒有發佈。

## R21 · 連跳落地回應

本機發現全程與單獨練習差距。執行 node scripts/landing.cjs 19510 probe/base webkit sample 951 585 後以 python3 -B scripts/contacts.py probe/base 核對。全程成功，落地預算退出 1，額外時間 7.5 ms。前八站替換中文字及沿用原觸點放手均未消除長間隔。

* Q84 PASS。最後一個選路掣退場時，軌道垂直移動 13 → 0 px。最後三秒軌道垂直移動 6 → 0 px，時間水平及垂直移動 6、3 → 0、0 px。旗標只佔沒有分岔的最後兩站。實際練習兩輪各跳五次。兩個瀏覽器各驗六種尺寸、181 個倒數值及 25 個進度。獨立覆核建議補橫向檢查，已補卡闊、軌道左右端及距離右緣並重跑。
* 72 組原生、41 項 Node、12 組 Web 回歸通過。兩個 ConfigFile 錯誤只在預期的受損檔復原案例。短橫屏 717 個取樣與搖桿最少相隔 5.25 px，兩版旋轉及重排共 466 次取樣，沒有相交。對照兩版匯出，13 個場景解壓後差異限於節點編號。沒有調低渲染解析度或反鋸齒。
* 正式量度。WebKit 27.2 及 Chrome 160 各三對，全部 24 跳、零跌落、無未配對場次。共 288 跳，另有 12 次獨立啟動。所有同站加速選擇相同。WebKit 第三對的整機負載中位數 11.97 → 20.26，起跳位置最大差距 0.882 m，仍按原則保留。
* Q82 FAIL。WebKit 首次到站額外時間 11 → 11.5 ms，目標 ≤4 ms 且減少三成。落地後 120 ms 內超過 25 ms 的間隔 55 / 572 → 51 / 579。首五幀合計中位數 83.5 → 84.5 ms。
* Q83 WebKit FAIL。最慢 1% 和全程載入未達門檻。平均 59.82 → 59.69 FPS，最慢 1% 32.77 → 29.09 FPS，P95 18 → 18 ms，P99 25 → 27 ms。超過 25 ms 共 235 → 198，超過 50 ms 共 21 → 15。場次就緒 3687 → 4224 ms，另測冷啟動 3529 → 3258 ms。首次回報第 24 站的三對依次為 47 → 66、60 → 84、36 → 71 ms。不能由總慢幀較少推論手感改善。
* Q83 Chrome 桌面預算 PASS。平均 59.99 → 59.96 FPS，最慢 1% 51.9 → 50.01 FPS，P95 18 → 17.8 ms，P99 18.5 → 18.5 ms。超過 25 ms 共 7 → 6，超過 50 ms 共 0 → 1。場次就緒 4430 → 4780 ms，冷啟動 3797 → 3601 ms。首對新版第 22 站下一幀 406.5 ms，第二對 40.6 ms，第三對沒有超過 25 ms。原有 120 ms 內結束的間隔未計入 406.5 ms，另核算涵蓋窗口邊界的間隔，慢幀 3 / 647 → 6 / 639。保留原門檻及判定，單列這項回歸風險。
* 追加 WebKit 練習三對。從第 18 站到第 24 站，36 跳全數成功。第 22 站首幀中位數 16 → 17 ms、五幀 84 → 84 ms。第 24 站首幀 29 → 34 ms，五幀 82 → 98 ms。獨立練習亦需檢查結算切換，不能只查正式登頂存檔。
* 格紋測試。Chrome 六場練習第 22 站首五幀沒有超過 25 ms 的間隔。現有旗標五幀合計中位數 83.4 ms，直線填色 83.6 ms。沒有證據支持換畫法，原樣保留。這組測試不能排除首次繪製時的問題。
* R21 PARTIAL PASS。沒有更改遊戲規則、資產、渲染畫質或存檔。獨立覆核只適用於 Q84 初次交付，後續補測與報告為 SELF-REVIEW。實體 iPhone Safari、長玩發熱及玩家評分 UNVERIFIED。留在本機，未發佈。

## R22 · 看見登頂

R21 覆核完成。原版六跳試驗重現超過 25 ms 的登頂間隔，退出 1。已確認隱藏成績卡會避開短測停頓，但玩家需要完整結果與即時選項，只作診斷。

R22 初驗。原生五款角色及重播還原已通過。首次正式式樣在 WebKit 通過三類登頂及八個尺寸，目視短屏有控件被遮半邊。獨立練習第一組曾錄到 109 ms，暫未通過效能。

### R22 · 五個角色，五種跑法

R22 追加角色改造。已保存五款原版的同時刻立姿、背面、空中姿勢和繪製成本。近鏡初次被起點家具擋住，將取景距離固定在 1.39 m 重拍。

### Q92 · 助跑前都要認得出

Q90–91 第一次 WebKit 取樣已有五次獨立的實際選角、跳躍、儲存及重開。十種尺寸完整。第二輪專注於起跳之前的角色個性和追尾辨識。

### R22 · 第二輪覆核

第一輪新版尾六站五人都能以六跳零跌完成，輸出兩角度相片。獨立覆核認為角色及留影可接受，有一項要改善。320 × 568 正常登頂第一屏的建議練習按鈕未完全露出。Q86 追加按鈕邊界測試。以相片仍在編碼時轉屏或退出作 Q89 延遲回覆檢查。三對新舊版第 24 站練習初測首幀中位 28 → 50 ms，五幀 85 → 100 ms，未達 Q85。會分開量度顯示結算卡及實際近鏡，診斷結果不當驗收。

### R22 · 角色實跑與升級

Q91 壓力測試重現暴龍在第 16 站離邊九步，半空取到二段跳後首下未扣次數。只撤走這一腳多出的 0.05 秒。五人同一測試各餘兩次，無道具時保留暴龍補跳。Q86 縮短窄直屏分段列的垂直間距，保留按鈕高度。R21 → R22 五次 WebKit 真實儲存與冷開，選角一致，重新揀角色前記錄連上一份備份相同。

### R22 · 四組輸入對照

完整 R21 對 R22 正式量度在兩個瀏覽器各三對，共 288 次成功跳躍。WebKit 第 2 對舊版在第 11 跳失手，該對保留並補第 4 對。練習登頂首幀中位數 51 → 26 ms，五幀合計 116 → 83 ms，此後半秒沒有新慢幀。全程登頂首幀 52 → 75 ms。Q85 及 Q88 未過。另清楚錄到相同輸入的首次落地。阿朗短助跑多 45.09 厘米，小澄轉向多 20.2 厘米並縮短相同向前距離，大力剛反推少衝 65 厘米。暴龍同速遞員第 47 格離邊，離邊後第九步收到跳掣。暴龍成功向上，速遞員需靠扶邊返上平台。此為指定操作下的量度，不能當成每一跳固定加乘。

### R22 · 四個角色完成全程

四個新角色都在正常 WebKit 匯出由起點觸控跳到太陽傘，每款有一場順序 24 跳、零跌落、完成時仍是同一角色。R21 四個對應欄位也有完整一場。14 次啟動中共有 8 場完成、2 場失手、4 場中斷。失手包括 R22 暴龍第 11 跳未到下一站、R21 菠蘿油俠欄第 21 跳跌回第 4 站。另四場是舊版雪糕筒工頭欄的擷取作業中斷。以上用來證實角色能完整遊玩，不用於估算玩家完成率或改善幅度。

### R22 · 登頂的實測取捨

Q85 預先建立分段行的測試版本已捨棄。四組交替 WebKit QA 觸控測試的首幀和前半秒峰值中位數均由 27 增至 42 ms，五幀合計由 84.5 增至 101 ms，開始可操作 3926.5 增至 4438 ms。沒有把這項實驗帶入試玩版。Q88 補查 Chrome 兩個完整時間線，第 22 站兩版都未重現長幀，原因未確定。

### R22 · 重製來源與選角存檔

角色生成腳本在外置副本重新製作四份資源，15 組模型及每人四個動作逐一比對通過。兩排選角圖逐位元一致。WebKit、Chrome 分別完成五人實跳及儲存重開，兩個版本間五個選角欄位與舊資料相符。兩引擎各用八個視窗測試到站卡，包含 320 × 568 底部完整命中範圍，轉屏和取消後舊相片沒有覆蓋新預覽。

### R22 · 本機驗收節點

R22 功能覆核完成。77 組原生測試、41 項 Node 測試、12 組 Web 回歸、15 組選角與操作等檢查及兩個引擎的隔離存檔測試正常退出。瀏覽器分別確認 16 和 17 項儲存行為，包括 Chrome 測試程序中斷後重開。新舊版各五場實際尾六跳錄影均完成。獨立唯讀覆核未發現角色功能阻塞，指出 Q85、Q88 未過，未予整體發行通過。原生及網頁測試用途與正常時鐘量度分開。

## R23 · 連跳與登頂幀時間

WebKit 首次重跑完整 24 跳。第 1 至 23 站遊戲主回調中位 6 ms，下一次觀察前還有 26 ms 左右。截短停留及 QA 垂直落地均不能重現相同的普通到站開銷，保留完整操作的時序。額外取樣找到瀏覽器等待畫布交付及漸層色彩轉換，尚待對照。

### R23 · 收尾交接

保留手機支架分組版。完整畫質及正常時鐘各三對 WebKit、Chrome 合計 288 跳零跌，另保留一對新版第 21 跳失手的記錄。WebKit 正式登頂首幀中位數 103 → 72 ms，練習 29 → 23 ms。連跳額外時間 12 → 10 ms，第 22 站首幀 44 → 48 ms。主機負載及起跳點有差異，不能推論所有手機都更快。77 套 Godot、41 項 Node 和 12 套 Web 核心回歸通過。依 Owner 指示收尾，未完成的延伸測試不列作通過。

## R24 · 落地存檔與續玩

WebKit 實跑重現同幀多次提交和鬆手後書籤落後。先驗證正常及不安全落地，再比較新版。

Q97 和 Q98 的功能驗證通過。獨立覆核指出第 8 站轉盤與固定木邊共用站號，原先的速度門檻不足。先重現未能保存木邊，再改成確認書籤有效後才重設時間。新增原生測試會一直保持接地走出唱盤，然後重開驗證。最終本機匯出 a7dda7827708。選跑 24 套原生，另有 41 項 Node 測試通過。初稿的全套原生回歸在改版時終止，未在最終版跑齊全部 80 套。兩個瀏覽器都在重載前讀到第一站已完成的交易，重開後續玩 1 跳、零跌。
