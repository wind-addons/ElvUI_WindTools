local W = unpack((select(2, ...))) ---@type WindTools

W.Changelog[426] = {
	RELEASE_DATE = "2026/12/30",
	IMPORTANT = {
		["zhCN"] = {
			"最低支持的 ElvUI 版本提升到 16.05.",
		},
		["zhTW"] = {
			"最低支援的 ElvUI 版本提升到 16.05.",
		},
		["enUS"] = {
			"Minimum supported ElvUI version raised to 16.05.",
		},
		["koKR"] = {
			"최소 지원 ElvUI 버전이 16.05로 상향되었습니다.",
		},
		["ruRU"] = {
			"Минимальная поддерживаемая версия ElvUI повышена до 16.05.",
		},
	},
	NEW = {
		["zhCN"] = {
			"[联系人] 新增排序方式设置: 默认、名字、姓氏 (WoW 永恒版)、职业、服务器和阵营. 最多可以组合三级排序, 例如姓氏、职业、阵营.",
		},
		["zhTW"] = {
			"[聯絡人] 新增排序方式設定: 預設、名字、姓氏 (WoW 永恆版)、職業、伺服器和陣營. 最多可以組合三級排序, 例如姓氏、職業、陣營.",
		},
		["enUS"] = {
			"[Contacts] Added a Sort By option: Default, First Name, Last Name (WoW Forever), Class, Realm, and Faction. Up to three levels can be combined, for example Last Name, then Class, then Faction.",
		},
		["koKR"] = {
			"[우편 연락처] 정렬 기준 옵션을 추가했습니다: 기본값, 이름, 성 (WoW 포에버), 직업, 서버명, 진영. 최대 3단계까지 조합할 수 있습니다. 예: 성, 직업, 진영 순.",
		},
		["ruRU"] = {
			"[Контакты] Добавлена настройка сортировки: по умолчанию, по имени, по фамилии (WoW Forever), по классу, по игровому миру и по фракции. Можно объединить до трёх уровней, например: фамилия, затем класс, затем фракция.",
		},
	},
	IMPROVEMENT = {
		["zhCN"] = {
			"[美化外观] 更新了 Auctionator 皮肤以适配当前版本. 搜索结果列表、出售物品、购买对话框、标签和设置面板会重新套用皮肤.",
			"[美化外观] 更新 BugSack 皮肤. 高亮按钮、标题栏搜索框和发送对话框会套用皮肤, 发送按钮使用信封图标.",
			"[美化外观] BugSack 在窗口上方的信息条中显示 ElvUI、WindTools 和游戏版本.",
			"[矩形小地图] ElvUI 小地图为圆形时, 不再套用矩形遮罩和方形背景. 关闭旋转后不会再出现方形背景.",
			"[美化外观] 小地图皮肤会移除暴雪边框, 圆形小地图在开启或关闭旋转时都保持无边框.",
			"[联系人] 在 WoW 永恒版中, 联系人鼠标提示不再显示服务器一行, 因为该版本的角色没有服务器.",
			"[美化外观] 准备确认的阴影跟随对话框. 自己发起准备确认时会隐藏空白框架, 避免挡住其他插件的按钮.",
			"[美化外观] 更新了 WoW 永恒版 RareScanner 皮肤. 警报按钮、过滤按钮、拾取栏、鼠标提示和世界地图搜索框会套用皮肤.",
		},
		["zhTW"] = {
			"[美化外觀] 更新了 Auctionator 皮膚以適配當前版本. 搜尋結果列表、出售物品、購買對話框、標籤和設定面板會重新套用皮膚.",
			"[美化外觀] 更新 BugSack 外觀. 醒目提示按鈕、標題列搜尋框和傳送對話框會套用外觀, 傳送按鈕使用信封圖示.",
			"[美化外觀] BugSack 在視窗上方的資訊列中顯示 ElvUI、WindTools 和遊戲版本.",
			"[矩形小地圖] ElvUI 小地圖為圓形時, 不再套用矩形遮罩和方形背景. 關閉旋轉後不會再出現方形背景.",
			"[美化外觀] 小地圖外觀會移除暴雪邊框, 圓形小地圖在開啟或關閉旋轉時都保持無邊框.",
			"[聯絡人] 在 WoW 永恆版中, 聯絡人滑鼠提示不再顯示伺服器一行, 因為該版本的角色沒有伺服器.",
			"[美化外觀] 準備確認的陰影跟隨對話框. 自己發起準備確認時會隱藏空白框架, 避免擋住其他插件的按鈕.",
			"[美化外觀] 更新了 WoW 永恆版 RareScanner 皮膚. 警報按鈕、過濾按鈕、拾取欄、滑鼠提示和世界地圖搜尋框會套用皮膚.",
		},
		["enUS"] = {
			"[Skins] Updated the Auctionator skin for the current Auctionator. Result lists, the selling item, buy dialogs, tabs, and the options panels are skinned again.",
			"[Skins] Updated the BugSack skin. The Highlight button, title search box, and send dialog are skinned, and the send button uses the mail icon.",
			"[Skins] BugSack shows ElvUI, WindTools, and the WoW version in a bar above the window.",
			"[Rectangle Minimap] While the ElvUI minimap is a circle, the rectangle mask and square backdrop are no longer applied. Turning rotate off no longer brings the square backdrop back.",
			"[Skins] The minimap skin removes the Blizzard frame so a circular minimap stays bare with rotate on or off.",
			"[Contacts] The Realm line is no longer shown in the contact tooltip on WoW Forever, where characters have no realm.",
			"[Skins] The ready check shadow follows the dialog. Starting a ready check hides the empty frame so it does not cover buttons from other addons.",
			"[Skins] Updated the RareScanner skin for WoW Forever. The alert button, filter buttons, loot bar, tooltips, and world map search box are skinned.",
		},
		["koKR"] = {
			"[스킨] 현재 Auctionator에 맞게 스킨을 업데이트했습니다. 결과 목록, 판매 아이템, 구매 대화상자, 탭, 설정 패널에 스킨이 다시 적용됩니다.",
			"[스킨] BugSack 스킨을 업데이트했습니다. 강조 버튼, 제목 표시줄 검색창, 보내기 대화상자에 스킨을 적용하고, 보내기 버튼은 우편 아이콘을 사용합니다.",
			"[스킨] BugSack이 창 위 막대에 ElvUI, WindTools, WoW 버전을 표시합니다.",
			"[미니맵 비율 조정] ElvUI 미니맵이 원형일 때는 직사각형 마스크와 사각형 배경을 적용하지 않습니다. 회전을 꺼도 사각형 배경이 다시 나타나지 않습니다.",
			"[스킨] 미니맵 스킨이 블리자드 테두리를 제거하여, 원형 미니맵이 회전을 켜거나 꺼도 테두리 없이 유지됩니다.",
			"[우편 연락처] WoW 포에버에서는 캐릭터에 서버가 없으므로 연락처 툴팁에 서버명 줄을 더 이상 표시하지 않습니다.",
			"[스킨] 전투 준비 확인 그림자가 대화상자를 따라갑니다. 직접 전투 준비를 시작하면 빈 프레임을 숨겨 다른 애드온 버튼을 가리지 않습니다.",
			"[스킨] WoW 포에버 RareScanner 스킨을 업데이트했습니다. 경보 버튼, 필터 버튼, 전리품 바, 툴팁, 세계 지도 검색창에 스킨을 적용합니다.",
		},
		["ruRU"] = {
			"[Скины] Скин Auctionator обновлён под текущую версию. Списки результатов, предмет продажи, окна покупки, вкладки и панели настроек снова получают скин.",
			"[Скины] Скин BugSack обновлён. Кнопка выделения, поле поиска в заголовке и окно отправки получают скин, а кнопка отправки использует значок почты.",
			"[Скины] BugSack показывает версии ElvUI, WindTools и WoW на полосе над окном.",
			"[Прямоугольная миникарта] Пока миникарта ElvUI круглая, прямоугольная маска и квадратный фон больше не применяются. Выключение вращения больше не возвращает квадратный фон.",
			"[Скины] Скин миникарты убирает рамку Blizzard, поэтому круглая миникарта остаётся без рамки и при включённом, и при выключенном вращении.",
			"[Контакты] В WoW Forever строка игрового мира больше не отображается в подсказке контакта, так как у персонажей там нет игрового мира.",
			"[Скины] Тень проверки готовности следует за окном. При запуске проверки пустая рамка скрывается и больше не перекрывает кнопки других аддонов.",
			"[Скины] Скин RareScanner обновлён для WoW Forever. Кнопка оповещения, кнопки фильтра, панель добычи, подсказки и поиск на карте мира получают скин.",
		},
	},
}
