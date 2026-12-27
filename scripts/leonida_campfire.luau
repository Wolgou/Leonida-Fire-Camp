-- Leonida Campfire 0.20.0 | VISE Luau | GTA VI 1.0.2.1 offline
-- Source only. See README_FR.md before installing.
local CFG = {
    chairYaw=math.pi, chairHeight=0.44, chairForward=0.25, bedHeight=0.025, pillowDrop=0.13, matLift=0.10,
    distance = 3.0, cleanupDistance = 70.0,
    groundTimeout = 2.5, assetTimeout = 8.0, spawnTimeout = 12.0,
    maxSlope = 0.85, maxGroundDelta = 2.0,
    pit = "prop_am_firepit_01a",
    logs = "prop_am_firewood_pile_01a",
    asset = "ent_core_amb", effect = "ent_amb_fire_campfire",
    effectScale = 1.0, effectHeight = 0.45,
    lightRange = 7.0, lightIntensity = 3.0,
}

local camp = nil
local rest = nil
local nearCamp=false
local guest=nil
local nearBed=false
local spot=nil
local LEAN=0x2B70AE24 -- itemuse_sit_chair_leanback
local CHAIR=0xCE2530B4 -- sit_chair
local function facing(dx,dy)
    local a=math.atan2 and math.atan2(-dx,dy) or math.atan(-dx,dy)
    return a%(2*math.pi)
end
local LOUNGE=0xC244946D -- lying_ground_onback
local PHONE=0x9074D356 -- lying_ground_onback_cellphone
local DRINK=0xCC094284 -- sit_ground_drink
local PILLOW=0xCFA764BC -- lying_ground_sleep_pillow
local SLEEP_HASH=0xCCB80502 -- lying_ground_facedown_sleep, VISE scenario catalogue
local SIT_HASH=0x74A70E3A -- sit_ground
-- Actual 64-bit model keys, not protagonist PERSCHAR identities.
-- Kerosene research: player_story000_00 (Lucia) / _01 (Jason).
local guestModels={
    lucia={name="player_story000_00",key="0x6B13B6B43F959856",character=0xD058819F}, -- vise-validate: model-hash
    jason={name="player_story000_01",key="0xFBF1DAE41545B75D",character=0x072B3FF4}, -- vise-validate: model-hash
}
-- Raw VISE GameUI bridge; the title itself polls INPUT_CONTEXT_A/X/Y/B.
local context={id=nil,generation=nil,stage="prompt",wait=0,age=0,closing=false,lastError=nil}
local closeContext
local sleepHours = {1,2,3,4,5,6,7,8,9,10,11,12}
local sleepIndex = 6
local pendingMenuAction = nil
local warned = false
-- Localize visible text only. Never translate action IDs, keys or saved values.
-- Codes and compatibility IDs documented by 0xAuro/NativeQuit (src/lang.rs).
local I={code="fr", timer=0, codes={"fr","en","de","it","es","pt","pl","ru","ko","ja","zh","tr"},map={}}
do
    local aliases={"fr fr-fr french","en en-us en-gb american english","de de-de german","it it-it italian","es es-es es-mx es-419 mx mex spanish mexican","pt pt-br pt-pt br brazilian portuguese","pl pl-pl polish","ru ru-ru russian","ko ko-kr kr korean","ja ja-jp jp japanese","zh zh-cn zh-tw zh-hans zh-hant cn tw chinese chs cht","tr tr-tr turkish"}
    for i,c in ipairs(I.codes) do
        I.map[c]={}
        I.map[i==1 and 1 or i==2 and 0 or i-1]=c
        for word in aliases[i]:gmatch("%S+") do
            for _,token in ipairs({word,(word:gsub("-","_"))}) do
                I.map[vise.joaat(token)%4294967296]=c
            end
        end
    end
    local data=[[
Installer le feu|Set up camp|Lager aufbauen|Monta campo|Montar campamento|Montar acampamento|Rozbij obóz|Разбить лагерь|캠프 설치|キャンプ設営|搭建营地|Kamp kur
Retirer le feu|Pack up camp|Lager abbauen|Smonta campo|Levantar campamento|Desmontar acampamento|Zwiń obóz|Свернуть лагерь|캠프 철거|キャンプ撤収|收起营地|Kampı topla
Ouvrir / fermer|Open / close|Öffnen / schließen|Apri / chiudi|Abrir / cerrar|Abrir / fechar|Otwórz / zamknij|Открыть / закрыть|열기 / 닫기|開閉|开关菜单|Aç / kapat
Installer (raccourci)|Set up (key)|Aufbauen (Taste)|Monta (tasto)|Montar (tecla)|Montar (tecla)|Rozbij (klawisz)|Разбить (клавиша)|설치 키|設営キー|搭建按键|Kur (tuş)
Retirer (raccourci)|Pack up (key)|Abbauen (Taste)|Smonta (tasto)|Recoger (tecla)|Desmontar (tecla)|Zwiń (klawisz)|Свернуть (клавиша)|철거 키|撤収キー|收起按键|Topla (tuş)
Reinitialiser les touches|Reset keys|Tasten zurücksetzen|Ripristina tasti|Restablecer teclas|Restaurar teclas|Resetuj klawisze|Сбросить клавиши|키 초기화|キーをリセット|重置按键|Tuşları sıfırla
Equipement et options >|Gear and settings >|Ausrüstung und Optionen >|Attrezzatura e opzioni >|Equipo y opciones >|Equipamento e opções >|Sprzęt i opcje >|Снаряжение и настройки >|장비 및 설정 >|装備と設定 >|装备和设置 >|Ekipman ve ayarlar >
Oui|Yes|Ja|Sì|Sí|Sim|Tak|Да|예|はい|是|Evet
Non|No|Nein|No|No|Não|Nie|Нет|아니요|いいえ|否|Hayır
Dormir|Sleep|Schlafen|Dormi|Dormir|Dormir|Śpij|Спать|잠자기|眠る|睡觉|Uyu
Se reposer|Rest|Ausruhen|Riposa|Descansar|Descansar|Odpocznij|Отдохнуть|휴식|休む|休息|Dinlen
Se relever|Get up|Aufstehen|Alzati|Levantarse|Levantar|Wstań|Встать|일어나기|起きる|起身|Kalk
Telephone|Phone|Handy|Telefono|Teléfono|Celular|Telefon|Телефон|휴대폰|スマホ|手机|Telefon
Ranger le telephone|Put phone away|Handy weglegen|Metti via il telefono|Guardar teléfono|Guardar celular|Schowaj telefon|Убрать телефон|휴대폰 넣기|スマホをしまう|收起手机|Telefonu kaldır
Retour|Back|Zurück|Indietro|Volver|Voltar|Wróć|Назад|뒤로|戻る|返回|Geri
Sans animation|Skip animation|Ohne Animation|Senza animazione|Sin animación|Sem animação|Bez animacji|Без анимации|애니메이션 생략|演出なし|跳过动画|Animasyonsuz
Options du couchage|Bed options|Schlafoptionen|Opzioni letto|Opciones de descanso|Opções de descanso|Opcje snu|Настройки сна|수면 옵션|睡眠設定|睡眠选项|Uyku ayarları
Repos allonge|Lie down|Hinlegen|Sdraiati|Tumbarse|Deitar|Połóż się|Лечь|눕기|横になる|躺下|Uzan
Consulter le telephone|Check phone|Handy ansehen|Guarda il telefono|Mirar teléfono|Ver celular|Sprawdź telefon|Проверить телефон|휴대폰 보기|スマホを見る|查看手机|Telefona bak
Annuler le repos|Cancel rest|Ruhe beenden|Annulla riposo|Cancelar descanso|Cancelar descanso|Przerwij odpoczynek|Прервать отдых|휴식 취소|休憩をやめる|取消休息|Dinlenmeyi iptal et
Interagir avec le feu|Use campfire|Lagerfeuer nutzen|Usa falò|Usar fogata|Usar fogueira|Użyj ogniska|У костра|모닥불 사용|焚き火を使う|使用篝火|Ateşi kullan
S'asseoir face au feu|Sit by the fire|Am Feuer sitzen|Siediti al fuoco|Sentarse al fuego|Sentar junto ao fogo|Usiądź przy ogniu|Сесть у костра|불 앞에 앉기|火のそばに座る|坐到火边|Ateşe otur
Cuisiner|Cook|Kochen|Cucina|Cocinar|Cozinhar|Gotuj|Готовить|요리|料理する|烹饪|Pişir
Manger|Eat|Essen|Mangia|Comer|Comer|Jedz|Поесть|먹기|食べる|进食|Ye
Legumes grilles|Grilled vegetables|Grillgemüse|Verdure grigliate|Verduras asadas|Legumes grelhados|Grillowane warzywa|Овощи на гриле|구운 채소|焼き野菜|烤蔬菜|Izgara sebze
Papillote|Foil fish|Folienfisch|Pesce al cartoccio|Pescado al papillote|Peixe no papelote|Ryba w folii|Рыба в фольге|생선구이|魚の包み焼き|纸包鱼|Folyoda balık
Annuler la cuisson|Stop cooking|Kochen abbrechen|Annulla cottura|Dejar de cocinar|Parar de cozinhar|Przerwij gotowanie|Отменить готовку|요리 취소|調理をやめる|停止烹饪|Pişirmeyi durdur
Annuler le repas|Stop eating|Essen abbrechen|Smetti di mangiare|Dejar de comer|Parar de comer|Przerwij jedzenie|Перестать есть|식사 취소|食事をやめる|停止进食|Yemeği bırak
Fermer|Close|Schließen|Chiudi|Cerrar|Fechar|Zamknij|Закрыть|닫기|閉じる|关闭|Kapat
Inviter|Invite|Einladen|Invita|Invitar|Convidar|Zaproś|Пригласить|초대|招待|邀请|Davet et
Avec|With|Mit|Con|Con|Com|Z|С|함께|一緒に|同行|Birlikte
On se pose ?|Sit together|Zusammensitzen|Sediamoci|Sentarse juntos|Sentar juntos|Usiądźmy|Посидим вместе|함께 앉기|一緒に座る|一起坐|Birlikte otur
Prendre un verre|Have a drink|Etwas trinken|Bevi qualcosa|Tomar algo|Tomar uma bebida|Napij się|Выпить|한잔하기|一杯飲む|喝一杯|Bir şey iç
Se dire au revoir|Say goodbye|Verabschieden|Saluta|Despedirse|Despedir-se|Pożegnaj się|Попрощаться|작별 인사|別れる|告别|Vedalaş
Discuter|Talk|Reden|Parla|Hablar|Conversar|Rozmawiaj|Поговорить|대화|話す|聊天|Konuş
Continuer|Continue|Weiter|Continua|Continuar|Continuar|Kontynuuj|Продолжить|계속|続ける|继续|Devam
Profiter du calme|Enjoy the quiet|Ruhe genießen|Goditi la calma|Disfrutar del silencio|Curtir o silêncio|Ciesz się ciszą|Насладиться тишиной|고요함 즐기기|静けさを楽しむ|享受宁静|Sessizliğin tadını çıkar
On reste encore ?|Stay a bit longer?|Noch bleiben?|Restiamo ancora?|¿Nos quedamos más?|Ficamos mais um pouco?|Zostaniemy dłużej?|Ещё посидим?|더 있을까?|もう少しいる？|再待会儿？|Biraz daha kalalım mı?
Tu te souviens de nous ?|Remember us?|Weißt du noch?|Ti ricordi di noi?|¿Te acuerdas de nosotros?|Lembra da gente?|Pamiętasz nas?|Помнишь нас?|우리 기억나?|覚えてる？|还记得我们吗？|Bizi hatırlıyor musun?
Un projet pour demain ?|Plans for tomorrow?|Morgen was vor?|Piani per domani?|¿Planes para mañana?|Planos para amanhã?|Plany na jutro?|Планы на завтра?|내일 계획은?|明日の予定は？|明天有计划吗？|Yarın ne yapalım?
Au coin du feu|By the fire|Am Feuer|Al fuoco|Junto al fuego|Junto ao fogo|Przy ogniu|У костра|모닥불 옆|火のそば|篝火旁|Ateş başında
Un moment a deux|Just us|Zu zweit|Solo noi|A solas|Só nós|We dwoje|Вдвоём|둘만의 시간|二人の時間|二人时光|Baş başa
Au camp|At camp|Im Lager|Al campo|En el campamento|No acampamento|W obozie|В лагере|캠프|キャンプ|营地|Kampta
Sac de couchage|Sleeping bag|Schlafsack|Sacco a pelo|Saco de dormir|Saco de dormir|Śpiwór|Спальник|침낭|寝袋|睡袋|Uyku tulumu
Chaise|Chair|Stuhl|Sedia|Silla|Cadeira|Krzesło|Стул|의자|椅子|椅子|Sandalye
Lanterne|Lantern|Laterne|Lanterna|Farol|Lanterna|Latarnia|Фонарь|랜턴|ランタン|提灯|Fener
Rechaud|Stove|Kocher|Fornello|Hornillo|Fogareiro|Kuchenka|Горелка|버너|コンロ|炉具|Ocak
Annuler|Cancel|Abbrechen|Annulla|Cancelar|Cancelar|Anuluj|Отмена|취소|キャンセル|取消|İptal
Suite|Next|Weiter|Avanti|Siguiente|Próximo|Dalej|Далее|다음|次へ|下一页|Sonraki
Allumer|Turn on|Einschalten|Accendi|Encender|Ligar|Włącz|Включить|켜기|オン|开启|Aç
Eteindre|Turn off|Ausschalten|Spegni|Apagar|Desligar|Wyłącz|Выключить|끄기|オフ|关闭|Kapat
Eteinte|Off|Aus|Spenta|Apagada|Desligada|Wyłączone|Выкл.|꺼짐|オフ|已关|Kapalı
Station|Station|Sender|Stazione|Emisora|Estação|Stacja|Станция|방송국|放送局|电台|İstasyon
Station precedente|Previous station|Voriger Sender|Stazione precedente|Emisora anterior|Estação anterior|Poprzednia stacja|Предыдущая станция|이전 방송국|前の局|上一电台|Önceki istasyon
Station suivante|Next station|Nächster Sender|Stazione successiva|Siguiente emisora|Próxima estação|Następna stacja|Следующая станция|다음 방송국|次の局|下一电台|Sonraki istasyon
Roue des stations|Radio wheel|Senderrad|Ruota radio|Rueda de radio|Roda de rádio|Koło stacji|Колесо радио|라디오 휠|ラジオホイール|电台转盘|Radyo çarkı
Reglages|Settings|Einstellungen|Impostazioni|Ajustes|Configurações|Ustawienia|Настройки|설정|設定|设置|Ayarlar
Changer le volume|Change volume|Lautstärke ändern|Cambia volume|Cambiar volumen|Mudar volume|Zmień głośność|Изменить громкость|음량 조절|音量変更|调整音量|Ses ayarı
Radio du camp|Camp radio|Lagerradio|Radio del campo|Radio del campamento|Rádio do acampamento|Radio obozowe|Радио в лагере|캠프 라디오|キャンプラジオ|营地电台|Kamp radyosu
Boombox au prochain camp|Radio at next camp|Radio im nächsten Lager|Radio al prossimo campo|Radio en el próximo campamento|Rádio no próximo acampamento|Radio w kolejnym obozie|Радио в следующем лагере|다음 캠프에 라디오|次のキャンプにラジオ|下次放置音响|Sonraki kampta radyo
Ancienne boombox rouge|Classic red radio|Altes rotes Radio|Vecchia radio rossa|Radio roja clásica|Rádio vermelho antigo|Stare czerwone radio|Старое красное радио|구형 빨간 라디오|赤い旧型ラジオ|旧红色音响|Eski kırmızı radyo
Coussin plus bas (-4 cm)|Lower pillow (-4 cm)|Kissen tiefer (-4 cm)|Cuscino basso (-4 cm)|Bajar almohada (-4 cm)|Baixar travesseiro (-4 cm)|Niższa poduszka (-4 cm)|Подушка ниже (-4 см)|베개 낮추기 (-4 cm)|枕を下げる (-4 cm)|降低枕头 (-4 cm)|Yastığı alçalt (-4 cm)
Couchage sureleve|Raised mat|Erhöhte Matte|Tappetino rialzato|Esterilla elevada|Colchonete elevado|Podwyższona mata|Приподнятый коврик|매트 높이기|マットを上げる|抬高睡垫|Matı yükselt
Boombox / marche-arret|Radio on/off|Radio ein/aus|Radio on/off|Encender/apagar radio|Ligar/desligar rádio|Włącz/wyłącz radio|Радио вкл/выкл|라디오 켜기/끄기|ラジオ切替|音响开关|Radyo aç/kapat
Volume boombox|Radio volume|Radiolautstärke|Volume radio|Volumen de radio|Volume do rádio|Głośność radia|Громкость радио|라디오 음량|ラジオ音量|音量|Radyo sesi
Retourner la chaise|Flip chair|Stuhl drehen|Gira sedia|Girar silla|Virar cadeira|Obróć krzesło|Повернуть стул|의자 돌리기|椅子を回す|旋转椅子|Sandalyeyi döndür
Camera de repos|Rest camera|Ruhekamera|Telecamera riposo|Cámara de descanso|Câmera de descanso|Kamera odpoczynku|Камера отдыха|휴식 카메라|休憩カメラ|休息镜头|Dinlenme kamerası
Assise haute|Raised seat|Sitz erhöhen|Seduta alta|Asiento alto|Assento alto|Wysokie siedzisko|Высокое сиденье|좌석 높이기|高い座面|升高座位|Yüksek koltuk
Memoriser ma tenue|Remember outfit|Outfit merken|Memorizza abito|Recordar atuendo|Memorizar roupa|Zapamiętaj strój|Запомнить одежду|의상 기억|服装を記憶|记住服装|Kıyafeti hatırla
Renvoyer l'invite|Dismiss guest|Gast verabschieden|Congeda ospite|Despedir visita|Dispensar visita|Pożegnaj gościa|Отпустить гостя|손님 보내기|ゲストを帰す|送客|Misafiri uğurla
Interaction native pres du feu|Game prompts by fire|Interaktion am Feuer|Comandi al falò|Controles junto al fuego|Comandos junto à fogueira|Interakcje przy ogniu|Подсказки у костра|모닥불 상호작용|焚き火の操作|篝火互动|Ateş etkileşimi
Diagnostic : GameUI et invitations|GameUI and invite diagnostics|GameUI- und Einladungstest|Diagnosi GameUI e inviti|Diagnóstico de GameUI e invitaciones|Diagnóstico de GameUI e convites|Test GameUI i zaproszeń|Проверка GameUI и приглашений|GameUI 및 초대 진단|GameUIと招待の診断|界面和邀请诊断|GameUI ve davet testi
(temporaire)|(temporary)|(temporär)|(temporaneo)|(temporal)|(temporário)|(tymczasowo)|(временно)|(임시)|(一時)|(临时)|(geçici)
Repos au camp...|Resting...|Ausruhen...|Riposo...|Descansando...|Descansando...|Odpoczynek...|Отдых...|휴식 중...|休憩中...|休息中...|Dinleniliyor...
Fleches / croix directionnelle   Entree / A   Echap / B|Arrows / D-pad   Enter / A   Esc / B|Pfeile / Steuerkreuz   Enter / A   Esc / B|Frecce / croce   Invio / A   Esc / B|Flechas / cruceta   Intro / A   Esc / B|Setas / direcional   Enter / A   Esc / B|Strzałki / krzyżak   Enter / A   Esc / B|Стрелки / крестовина   Enter / A   Esc / B|방향키   Enter / A   Esc / B|方向キー   Enter / A   Esc / B|方向键   Enter / A   Esc / B|Yön tuşları   Enter / A   Esc / B
Appuyer sur une touche|Press a key|Taste drücken|Premi un tasto|Pulsa una tecla|Pressione uma tecla|Naciśnij klawisz|Нажмите клавишу|키 입력|キー入力|按下按键|Bir tuşa bas
Touches sauvegardees.|Keys saved.|Tasten gespeichert.|Tasti salvati.|Teclas guardadas.|Teclas salvas.|Zapisano klawisze.|Клавиши сохранены.|키 저장됨|キー保存済み|已保存按键|Tuşlar kaydedildi.
Touche deja utilisee. Choisir une autre.|Key in use. Try another.|Taste belegt.|Tasto in uso.|Tecla en uso.|Tecla em uso.|Klawisz zajęty.|Клавиша занята.|사용 중인 키|使用中のキー|按键已占用|Tuş kullanımda.
Modification annulee.|Change cancelled.|Abgebrochen.|Annullato.|Cambio cancelado.|Alteração cancelada.|Anulowano.|Отменено.|변경 취소|変更取消|已取消|İptal edildi.
Secours|Recovery|Notzugriff|Recupero|Recuperación|Recuperação|Przywracanie|Восстановление|복구|復旧|恢复|Kurtarma
Camp : inactif|Camp off|Kein Lager|Nessun campo|Sin campamento|Sem acampamento|Brak obozu|Нет лагеря|캠프 없음|未設営|未扎营|Kamp yok
Camp : active|Camp active|Lager aktiv|Campo attivo|Campamento activo|Acampamento ativo|Obóz aktywny|Лагерь разбит|캠프 활성|設営済み|已扎营|Kamp aktif
En cours|Working|In Arbeit|In corso|En curso|Em andamento|W toku|В процессе|진행 중|処理中|处理中|İşleniyor
Repos termine|Rest complete|Ausgeruht|Riposo finito|Descanso terminado|Descanso concluído|Koniec odpoczynku|Отдых завершён|휴식 완료|休憩終了|休息结束|Dinlenme tamam
Oui. On a enfin du temps pour nous.|Yeah. Finally, some time for us.|Ja. Endlich Zeit für uns.|Sì. Finalmente un po’ di tempo per noi.|Sí. Por fin tiempo para nosotros.|Sim. Até que enfim um tempo pra gente.|Tak. Wreszcie czas dla nas.|Да. Наконец-то время для нас.|응. 드디어 우리만의 시간이야.|うん。やっと二人の時間だね。|好啊，终于有二人时间了。|Evet. Sonunda baş başayız.
Encore un peu. Viens plus pres.|A little longer. Come closer.|Noch etwas. Komm näher.|Ancora un po’. Avvicinati.|Un poco más. Acércate.|Mais um pouco. Chega perto.|Jeszcze chwilę. Chodź bliżej.|Ещё немного. Сядь поближе.|조금만 더. 가까이 와.|もう少し。こっちに来て。|再待会儿。靠近点。|Biraz daha. Yaklaş.
Notre premiere viree ? Tu avais rate la sortie.|Our first drive? You missed the exit.|Die erste Fahrt? Du hast die Ausfahrt verpasst.|Il primo giro? Hai mancato l’uscita.|¿Nuestro primer viaje? Te pasaste la salida.|Lembra da viagem? Você perdeu a saída.|Pierwsza jazda? Pamiętasz ten zjazd?|Помнишь, как мы проехали поворот?|첫 드라이브? 출구를 놓쳤잖아.|初ドライブで出口を通り過ぎたよね。|第一次兜风？你错过了出口。|İlk gezimiz mi? Çıkışı kaçırmıştın.
Tu avais promis une nuit tranquille. Enfin !|You promised a quiet night. Finally!|Du hast Ruhe versprochen. Endlich!|Una notte tranquilla, finalmente!|Prometiste una noche tranquila. ¡Por fin!|Uma noite tranquila, enfim!|Wreszcie spokojna noc!|Наконец-то тихая ночь!|드디어 조용한 밤이네!|やっと静かな夜だね！|终于有个安静的夜晚了！|Sonunda sakin bir gece!
La plage au lever du soleil. Toi et moi.|The beach at sunrise. You and me.|Bei Sonnenaufgang am Strand. Du und ich.|In spiaggia all’alba. Io e te.|La playa al amanecer. Tú y yo.|Praia ao amanhecer. Eu e você.|Plaża o świcie. Ty i ja.|На пляж на рассвете. Ты и я.|해 뜰 때 바닷가에 가자. 우리 둘이.|夜明けの海へ。二人で。|日出时去海边。就咱俩。|Gün doğarken sahile. Sen ve ben.
Demain, je conduis. Tu choisis la route.|I drive tomorrow. You pick the route.|Morgen fahre ich. Du wählst die Route.|Domani guido io. Tu scegli la strada.|Mañana conduzco yo. Tú eliges la ruta.|Amanhã eu dirijo. Você escolhe a rota.|Jutro prowadzę. Ty wybierasz trasę.|Завтра я за рулём. Ты выбираешь маршрут.|내일은 내가 운전할게. 길은 네가 정해.|明日は私が運転する。道は任せたよ。|明天我开车，你选路线。|Yarın ben sürerim. Rotayı sen seç.
Aucune portion.|No meals left.|Keine Portion übrig.|Nessuna porzione.|Sin porciones.|Sem porções.|Brak porcji.|Нет порций.|남은 음식 없음|料理がありません|没有食物|Yemek kalmadı.
Endurance pleine ou indisponible.|Stamina full or unavailable.|Ausdauer voll oder nicht verfügbar.|Resistenza piena o non disponibile.|Resistencia llena o no disponible.|Vigor cheio ou indisponível.|Kondycja pełna lub niedostępna.|Выносливость полная или недоступна.|기력 최대 또는 사용 불가|スタミナ最大または利用不可|体力已满或不可用|Dayanıklılık dolu veya kullanılamıyor.
endurance recuperee.|stamina restored|Ausdauer erholt|resistenza recuperata|resistencia recuperada|vigor recuperado|kondycja odnowiona|силы восстановлены|기력 회복|スタミナ回復|体力恢复|dayanıklılık yenilendi
Preparation annulee.|Cooking cancelled.|Kochen abgebrochen.|Cottura annullata.|Cocción cancelada.|Preparo cancelado.|Anulowano gotowanie.|Готовка отменена.|요리 취소|調理中止|已取消烹饪|Pişirme iptal edildi.
Portion conservee.|Meal kept.|Portion behalten.|Porzione conservata.|Ración conservada.|Porção mantida.|Zachowano posiłek.|Порция сохранена.|음식 보관|料理を保持|已保留食物|Yemek saklandı.
Stock plein.|Storage full|Lager voll|Spazio esaurito|Inventario lleno|Estoque cheio|Brak miejsca|Нет места|저장 공간 부족|空きなし|已满|Depo dolu
Indisponible|Unavailable|Nicht verfügbar|Non disponibile|No disponible|Indisponível|Niedostępne|Недоступно|사용 불가|利用不可|不可用|Kullanılamıyor
Sauvegarde impossible|Save failed|Speichern fehlgeschlagen|Salvataggio fallito|Error al guardar|Erro ao salvar|Błąd zapisu|Ошибка сохранения|저장 실패|保存失敗|保存失败|Kayıt başarısız
Changer la langue|Language|Sprache|Lingua|Idioma|Idioma|Język|Язык|언어|言語|语言|Dil
]]
    for line in data:gmatch("[^\r\n]+") do
        local key,i=nil,0
        for word in line:gmatch("[^|]+") do
            i=i+1
            key=key or word
            I.map[I.codes[i]][key]=word
        end
    end
    local ok,lang=pcall(function() return vise.storage.get("campLanguage") end)
    I.manual=ok and type(lang)=="string" and I.map[lang] and lang or "auto"
end
function I.update(dt)
    I.timer=I.timer-dt
    if I.timer>0 then return end
    I.timer=3
    local lang=I.manual
    if lang=="auto" then
        local ok,id=pcall(function()
            if vise.native.resolve("LOCALIZATION::GET_CURRENT_LANGUAGE") then
                return vise.native.call("LOCALIZATION::GET_CURRENT_LANGUAGE","->i32")
            end
        end)
        if not ok or type(id)~="number" then return end
        lang=I.map[id%4294967296] or "en"
        if I.last~=id then vise.log("[Campfire] language "..tostring(id).." -> "..lang); I.last=id end
    end
    I.code=lang
end
function I.cycle()
    local nextCode=I.codes[1]
    for i,c in ipairs(I.codes) do if c==I.manual then nextCode=I.codes[i+1] or "auto" end end
    I.manual=nextCode
    pcall(function() vise.storage.set("campLanguage",nextCode) end)
    I.timer=0
end
function I.text(s)
    if I.code=="fr" or not s then return s end
    local d=I.map[I.code]
    if d[s] then return d[s] end
    if s:match("^Sauvegarde") or s=="Stockage bloque." then return d["Sauvegarde impossible"] end
    if s:match("^Repos interrompu") or s:match("^Animation refusee") or s:match("^Pose indisponible") or s:match("^Animation indisponible") then return d.Indisponible.." - "..d["Sans animation"] end
    if s:match("^Repas interrompu") or s:match("^Endurance refusee") then return d["Portion conservee."] end
    if s:match("^Erreur de restitution") or s:match("^Terminer l'action") or s:match("^Repas indisponible") or s:match("^modele absent") or s:match("^sol inadapte") then return d.Indisponible end
    if s:match("^Reglage station ") then return d.Station.." "..s:match("%d+$") end
    if s:match("refuse") or s:match("indisponible") or s=="Audio non confirme" or s=="Aucune station" or s=="Erreur audio" then return d.Indisponible end
    if s=="Allumer d'abord" then return d.Allumer end
    local ready=s:match("^(.-) en stock%.")
    if ready then return I.text(ready).." - "..d.Cuisiner.." > "..d.Manger end
    if s:find(" / ",1,true) then
        local a,b=s:match("^(.-) / (.+)$")
        if a and a~="Ouvrir" then return I.text(a).." / "..I.text(b) end
    end
    local who,line=s:match("^(%a+ %- )(.+)$")
    if who then return who..(d[line] or line) end
    if s:match("^Camp : ") then return d["En cours"] end
    if s:match("^Appuyer sur") then return d["Appuyer sur une touche"].." / Esc" end
    if s:match("^Secours") or s=="Acces de secours." then return d.Secours.." Ctrl + Shift + F9" end
    if s:match("^Tenue memorisee") then return d["Memoriser ma tenue"].." ✓" end
    if s:match("^Repos :") then return d["Annuler le repos"].." (Esc)" end
    local name,temp=s:match("^Inviter (%a+)(.*)$")
    if name then return d.Inviter.." "..name..(temp~="" and " "..d["(temporaire)"] or "") end
    for _,k in ipairs({"Dormir","Avec","Legumes grilles","Papillote","Station","Repos termine","Ouvrir / fermer","Installer (raccourci)","Retirer (raccourci)"}) do
        if s:sub(1,#k+1)==k.." " then return d[k]..s:sub(#k+1) end
    end
    return s
end

local notice,noticeTime="",0
local function log(msg)
    vise.log("[Campfire] " .. msg)
    if msg:sub(1,5)=="INFO:" then
        notice,noticeTime=msg:sub(7),3
    end
end
local pressed=vise.input.just_pressed
local function recoveryHeld()
    return vise.input.is_down and vise.input.is_down("CTRL") and vise.input.is_down("SHIFT")
end
local function readSaved()
    if not vise.storage then return nil end
    local ok,s=pcall(function()
        local value=vise.storage.get("bindings")
        if type(value)=="table" then return value end
        return {createKey=vise.storage.get("createKey"),removeKey=vise.storage.get("removeKey")}
    end)
    if ok then return s end
end
local function saveBindings(value)
    if not vise.storage then return false end
    return vise.storage.set("bindings",value)
end
-- Standalone keyboard-driven menu. Both editions embed the same controller.
-- F9 is the default; Ctrl+Shift+F9 is a fixed recovery shortcut.
local keys, allowed = {}, {}
local function add(k) keys[#keys+1]=k; allowed[k]=true end
for n=1,24 do add("F"..n) end
for n=65,90 do add(string.char(n)) end
for n=0,9 do add(tostring(n)); add("NUMPAD"..n) end
for _,k in ipairs({"PAGEUP","PAGEDOWN","HOME","END"}) do add(k) end
local function readBindings(saved)
    saved=type(saved)=="table" and saved or {}
    local used={}
    local function pick(value,default)
        if allowed[value] and not used[value] then used[value]=true; return value end
        if not used[default] then used[default]=true; return default end
        for _,k in ipairs({"PAGEUP","PAGEDOWN","F7","F8","F9"}) do
            if not used[k] then used[k]=true; return k end
        end
    end
    -- Preserve old create/remove choices when migrating from 0.2.
    local a=pick(saved.createKey,"F7")
    local b=pick(saved.removeKey,"F8")
    local c=pick(saved.menuKey,"F9")
    return {createKey=a,removeKey=b,menuKey=c,hotkeys=true,oldBox=saved.oldBox==true,lowPillow=saved.lowPillow==true,highMat=saved.highMat==true,radio=saved.radio~=false,flip=saved.flip==true,raised=saved.raised==true,cinema=saved.cinema~=false,gameUI=saved.gameUI~=false}
end
local B=readBindings(readSaved())
local menu={open=false,row=1,capture=nil,message=""}
local fields={[3]="menuKey",[4]="createKey",[5]="removeKey"}
local function commitBindings()
    local ok,result=pcall(saveBindings,{createKey=B.createKey,removeKey=B.removeKey,menuKey=B.menuKey,hotkeys=B.hotkeys,oldBox=B.oldBox,lowPillow=B.lowPillow,highMat=B.highMat,radio=B.radio,flip=B.flip,raised=B.raised,cinema=B.cinema,gameUI=B.gameUI})
    menu.message=ok and result~=false and "Touches sauvegardees." or "Sauvegarde impossible : session uniquement."
end
local page={items={},byId={}}
function page:add_toggle(id,label,desc,value,callback)
    local item={label=label,value=value,run=callback}
    table.insert(self.items,item);self.byId[id]=item
end
function page:add_action(id,label,desc,callback)
    self:add_toggle(id,label,desc,nil,callback)
end
function page:set_toggle(id,v) self.byId[id].value=v end
function page:set_label(id,v) self.byId[id].label=v end
local function pad(key,held)
    local f=vise.input.pad_just_pressed
    if held then f=vise.input.pad_is_down end
    if not f then return false end
    local ok,v=pcall(f,key)
    return ok and v==true
end
local function shortcut()
    if not pad("LS",true) then return nil end
    if pad("DPAD_DOWN") then return "remove" end
    if pad("DPAD_LEFT") then return "create" end
    if pad("DPAD_RIGHT") then return "settings" end
end
local function setOpen(open)
    menu.options=false
    menu.open=open
    menu.capture=nil
    menu.message=""
    if open then menu.row=1 end
end
local function selectKey(k)
    for _,field in ipairs({"menuKey","createKey","removeKey"}) do
        if field~=menu.capture and B[field]==k then
            menu.message="Touche deja utilisee. Choisir une autre."
            return
        end
    end
    B[menu.capture]=k
    menu.capture=nil
    commitBindings()
end
-- Returns a game action, if any. Input is sampled only on the game tick.
-- Never stop camp lifecycle processing merely because the menu is open.
local function menuInput()
    if recoveryHeld() and pressed("F9") then
        setOpen(true)
        menu.message="Acces de secours."
        return nil
    end
    if not menu.open then
        if not B.hotkeys then return nil end
        if pressed(B.menuKey) then setOpen(true)
        elseif pressed(B.removeKey) then return "remove"
        elseif pressed(B.createKey) then return "create" end
        return nil
    end
    if menu.options then
        local n=#page.items
        if pressed("ESCAPE") or pad("B") or pressed(B.menuKey) then menu.options=false;menu.row=8
        elseif pressed("UP") or pad("DPAD_UP") then menu.row=(menu.row-2)%n+1
        elseif pressed("DOWN") or pad("DPAD_DOWN") then menu.row=menu.row%n+1
        elseif pressed("ENTER") or pad("A") then
            local item=page.items[menu.row]
            if item.value~=nil then item.run(not item.value)
            elseif item==page.byId.lang then item.run()
            else item.run(); setOpen(false) end
        end
        return nil
    end
    if menu.capture then
        if pressed("ESCAPE") or pad("B") then menu.capture=nil; menu.message="Modification annulee."; return nil end
        for _,k in ipairs(keys) do
            if pressed(k) then selectKey(k); return nil end
        end
        return nil
    end
    if pressed(B.menuKey) or pressed("ESCAPE") or pad("B") then setOpen(false); return nil end
    if pressed("UP") or pad("DPAD_UP") then menu.row=(menu.row+6)%8+1
    elseif pressed("DOWN") or pad("DPAD_DOWN") then menu.row=menu.row%8+1
    elseif menu.row==7 and (pressed("LEFT") or pad("DPAD_LEFT")) then sleepIndex=(sleepIndex-2)%12+1
    elseif menu.row==7 and (pressed("RIGHT") or pad("DPAD_RIGHT")) then sleepIndex=sleepIndex%12+1
    elseif pressed("ENTER") or pad("A") then
        if menu.row==1 then setOpen(false); return "create"
        elseif menu.row==2 then setOpen(false); return "remove"
        elseif fields[menu.row] then menu.capture=fields[menu.row]; menu.message=""
        elseif menu.row==6 then B=readBindings(nil); commitBindings()
        elseif menu.row==7 then setOpen(false); return "sleep:"..sleepHours[sleepIndex]
        elseif menu.row==8 then menu.options=true;menu.row=1;menu.message="" end
    end
    return nil
end
local function menuRows()
    if menu.options then
        local labels={}
        local start=math.floor((menu.row-1)/8)*8
        for i=start+1,math.min(start+8,#page.items) do
            local item=page.items[i]
            table.insert(labels,I.text(item.label)..(item.value==nil and "" or " ["..I.text(item.value and "Oui" or "Non").."]"))
        end
        return labels
    end
    return {
        "Installer le feu",
        "Retirer le feu",
        "Ouvrir / fermer    ["..B.menuKey.."]",
        "Installer (raccourci)    ["..B.createKey.."]",
        "Retirer (raccourci)    ["..B.removeKey.."]",
        "Reinitialiser les touches",
        "Dormir "..sleepHours[sleepIndex].." h  < >",
        "Equipement et options >",
    }
end
local function menuHint()
    if menu.capture then return "Appuyer sur une touche | Echap : annuler" end
    return "Fleches / croix directionnelle   Entree / A   Echap / B"
end
-- Render on the always-on HUD layer; no VISE trainer/overlay menu is required.
local function hud()
    if not menu.open and not rest and noticeTime<=0 then return end
    local w,h=vise.ui.viewport_size()
    if not w or not h or w<1 or h<1 then return end
    if not menu.open and not rest then
        vise.ui.draw_text(w*0.15,h*0.81,I.text(notice),1,1,1,1)
        return
    end
    if rest then
        local alpha=rest.phase=="out" and math.min(1,rest.elapsed/0.5) or 0
        if rest.phase=="in" then alpha=1-math.min(1,rest.elapsed/0.5) end
        if alpha>0 then vise.ui.draw_rect(0,0,w,h,0,0,0,alpha) end
        if rest.recipe then
            local progress=rest.phase=="cook" and math.min(100,math.floor(rest.elapsed*25)) or math.min(100,math.floor(rest.observed*100/3))
            vise.ui.draw_text(w*0.36,h*0.84,I.text(rest.recipe.label).." / "..progress.."%",1,1,1,1)
        elseif alpha>0.5 then vise.ui.draw_text(w/2-70,h/2,I.text("Repos au camp..."),1,1,1,1)
        elseif rest.phase=="anim" then vise.ui.draw_text(w*0.36,h*0.89,I.text("Repos : annuler via interaction / Echap"),1,1,1,1) end
        return
    end
    local width=math.min(560,w*0.92)
    local height=math.min(430,h*0.9)
    local x,y=(w-width)/2,(h-height)/2
    local pad=math.min(18,width*0.035)
    local rowH=(height-110)/8
    if rowH<16 then return end
    local function rect(a,b,c,d,r,g,bl,alpha) vise.ui.draw_rect(a,b,c,d,r,g,bl,alpha) end
    local function text(a,b,s,r,g,bl) vise.ui.draw_text(a,b,s,r,g,bl,1) end
    rect(x,y,width,height,0.055,0.075,0.09,0.96)
    rect(x,y,width,4,0.98,0.50,0.22,1)
    text(x+pad,y+14,"LEONIDA CAMPFIRE",1,0.68,0.35)
    text(x+pad,y+36,I.text(camp and ("Camp : "..camp.phase) or "Camp : inactif"),0.76,0.83,0.86)
    for i,label in ipairs(menuRows()) do
        local ry=y+58+(i-1)*rowH
        if (menu.row-1)%8+1==i then rect(x+pad/2,ry,width-pad,rowH-3,0.26,0.16,0.10,1) end
        text(x+pad,ry+math.max(2,(rowH-16)/2),((menu.row-1)%8+1==i and "> " or "  ")..(menu.options and label or I.text(label)),1,1,1)
    end
    text(x+pad,y+height-44,I.text(menuHint()),0.85,0.88,0.9)
    text(x+pad,y+height-23,I.text(menu.message~="" and menu.message or "Secours : Ctrl + Maj + F9"),1,0.68,0.35)
end
local menuSupported=vise.ui and vise.ui.on_hud and vise.ui.viewport_size and vise.ui.draw_rect and vise.ui.draw_text
if menuSupported then vise.ui.on_hud(hud) end
local equipment={
    {"chair","Chaise","prop_am_chair_camping_01a",0,-1.55},
    {"lamp","Lanterne","prop_am_lantern_01a",1.8,1.3},
    {"stove","Rechaud","prop_am_camping_stove_01a",2.7,1.3}
}

local function duplicate(t)
    local d={}
    for k,v in pairs(t) do d[k]=v end
    return d
end
local function readGear()
    local ok,v=pcall(function() return vise.storage.get("campgear1") end)
    if not ok or (v~=nil and type(v)~="table") then return {blocked=true} end
    v=v or {}

    for _,key in ipairs({"grilled","papillote"}) do
        local n=v[key]
        if n==nil then n=0 end
        if type(n)~="number" or n<0 or n>1000000 or n%1~=0 then return {blocked=true} end
    end

    return v
end
local gear=readGear()
local function storeGear(d)
    if gear.blocked then return false end
    local ok,saved=pcall(function() return vise.storage.set("campgear1",d) end)
    if ok and saved==true then gear=d; return true end
    return false
end
local function owns(k) return (gear[k] or 0)>0 end

local function initOptions()
    local function action(id,label,description,command)
        page:add_action(id,label,description,function() pendingMenuAction=command end)
    end
    page:add_toggle("radioEnabled","Boombox au prochain camp","Pose gratuite, eteinte au depart.",B.radio,function(on)
        B.radio=on; commitBindings()
    end)
    page:add_toggle("oldBox","Ancienne boombox rouge","Changer de modele au prochain camp.",B.oldBox,function(on)
        B.oldBox=on; commitBindings()
    end)
    page:add_toggle("lowPillow","Coussin plus bas (-4 cm)","Au prochain camp.",B.lowPillow,function(on)
        B.lowPillow=on;commitBindings()
    end)
    page:add_toggle("highMat","Couchage sureleve","Ajouter 12 cm au prochain camp dans les herbes.",B.highMat,function(on)
        B.highMat=on; commitBindings()
    end)
    action("radioPower","Boombox / marche-arret","A proximite du feu.","radio:power")
    action("radioPrev","Station precedente","Stations du jeu.","radio:prev")
    action("radioNext","Station suivante","Stations du jeu.","radio:next")
    action("radioVolume","Volume boombox","25, 50, 75 ou 100 %.","radio:volume")
    for _,item in ipairs(equipment) do
        local id="equip_"..item[1]
        page:add_toggle(id,item[2],"",gear[id]==true,function(on)
            local d=duplicate(gear)
            d[id]=on
            storeGear(d)
        end)
    end
    page:add_toggle("mat","Sac de couchage","",gear.mat~=false,function(on)
        local d=duplicate(gear); d.mat=on; storeGear(d)
    end)
    page:add_action("lang","Language","",I.cycle)

    page:add_toggle("flip","Retourner la chaise","Inverse le dossier au prochain camp, sans tourner le joueur.",B.flip,function(on)
        B.flip=on; commitBindings()
    end)
    page:add_toggle("cinema","Camera de repos","Sur le tapis avec Leonida_camera.asi (VISE).",B.cinema,function(on)
        B.cinema=on; commitBindings()
    end)
    page:add_toggle("raised","Assise haute","Ajouter 6 cm si la pose est trop basse.",B.raised,function(on)
        B.raised=on; commitBindings()
    end)
    action("remember","Memoriser ma tenue","Une invitation, cette session. Changer ensuite de personnage.","remember")
    action("invite_lucia","Inviter Lucia (temporaire)","Cree une representation temporaire, sans modifier le personnage de l'histoire.","invite:lucia")
    action("invite_jason","Inviter Jason (temporaire)","Cree une representation temporaire, sans modifier le personnage de l'histoire.","invite:jason")
    action("dismiss","Renvoyer l'invite","Retire uniquement le PNJ cree par ce mod.","dismiss")
    page:add_toggle("gameui","Interaction native pres du feu","Controle par le jeu, sans raccourci manette.",B.gameUI,function(on)
        B.gameUI=on
        commitBindings()
    end)
    action("diagnostic","Diagnostic : GameUI et invitations","Ecrit les capacites et les modeles dans vise.log.","diagnostic")
    action("reset","Reinitialiser les touches","Remettre F9/F7/F8 et activer les raccourcis.","reset")
end
initOptions()
local function refreshOptions()
    page:set_toggle("lowPillow",B.lowPillow)
    page:set_toggle("highMat",B.highMat)
    page:set_toggle("oldBox",B.oldBox)
    page:set_toggle("radioEnabled",B.radio)
    page:set_label("lang",I.text("Changer la langue").." / "..I.manual.." ("..I.code..")")
    page:set_toggle("mat",gear.mat~=false)
    for _,item in ipairs(equipment) do
        local id="equip_"..item[1]
        page:set_toggle(id,gear[id]==true)
    end

    page:set_toggle("flip",B.flip)
    page:set_toggle("cinema",B.cinema)
    page:set_toggle("raised",B.raised)
    page:set_toggle("gameui",B.gameUI)
end
local function valid(h) return h ~= nil and vise.native.handle_valid(h) end
local function exists(h)
    return valid(h) and vise.native.call("ENTITY::DOES_ENTITY_EXIST", "h->b", h)
end
local function signed32(n)
    if n >= 2147483648 then return n - 4294967296 end
    return n
end
local function absDistance(x,y,z, a,b,c)
    return math.sqrt((x-a)^2 + (y-b)^2 + (z-c)^2)
end
local function player()
    local h = vise.native.call("PLAYER::PLAYER_PED_ID", "->h")
    if not exists(h) then return nil end
    return h
end
local function unsuitable(h)
    return vise.native.call("PED::IS_PED_IN_ANY_VEHICLE", "h,b,b,b->b", h, false,false,false)
        or vise.native.call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", h, true)
        or vise.native.call("ENTITY::IS_ENTITY_IN_WATER", "h->b", h)
end
local function ground(x,y,z)
    vise.native.call("STREAMING::REQUEST_COLLISION_AT_COORD", "v3->", x,y,z)
    if not vise.native.call("ENTITY::HAS_COLLISION_LOADED_AROUND_POSITION", "v3->b", x,y,z) then return nil end
    local outZ, normal = buffer.create(4), buffer.create(16)
    if not vise.native.call("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD", "v3,buf,buf->b",
        x,y,z+1.5, outZ,normal) then return nil end
    local gz, nz = buffer.readf32(outZ,0), buffer.readf32(normal,8)
    if gz ~= gz or nz ~= nz or math.abs(gz-z) > CFG.maxGroundDelta or nz < CFG.maxSlope then return nil end
    return gz
end
local function deleteOwned(h)
    if exists(h) then
        vise.native.call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", h,true,true)
        vise.native.call("ENTITY::DELETE_ENTITY", "buf->", buffer.fromstring(h))
    end
end
local function stopVisual(c)
    if c.fx then
        vise.native.call("GRAPHICS::STOP_PARTICLE_FX_LOOPED", "i32->", c.fx)
        c.fx = nil
    end
end
local stopRest
local function requestCleanup(reason)
    if stopRest then stopRest() else rest=nil end
    nearCamp=false
    if closeContext then closeContext("nettoyage") end
    if guest then guest.dismiss=true end
    if not camp then return end
    if camp.phase ~= "cleanup" then
        camp.phase = "cleanup"
        log("Extinction : " .. reason)
    end
end
-- Each request ID belongs to this mod, never search/delete nearby world props.
local function poll(c)
    if not c.req then return true end
    local status, h = vise.native.call("VISE::_CREATE_RESULT", "u32->i32,h", c.req)
    if status == 1 then return false end
    if status == 2 and valid(h) then
        c.entities[#c.entities+1] = h
    end
    vise.native.call("VISE::_CREATE_RELEASE", "u32->", c.req)
    c.req = nil
    return true, status == 2 and valid(h)
end
local function protectedActor(h)
    if h==player() or vise.native.call("PED::IS_PED_A_PLAYER","h->b",h) then return true end
    local partner=vise.native.call("PLAYER::_GET_PARTNER_PED","->h")
    if valid(partner) and h==partner then return true end
    local record=vise.native.call("PERSCHAR::_GET_PERSCHAR_INDEX_FROM_PED_INDEX","h->h",h)
    return valid(record) and vise.native.call("PERSCHAR::_IS_PERSISTENT_CHARACTER_VALID","h->b",record)
end
-- Only collections allocated here are released. A remembered outfit is single-use.
local remembered={}
local function releaseLook(c)
    if c~=nil then
        local ok=pcall(vise.native.call,"MISC::_RELEASE_OUTFIT_COLLECTION","i32->",c)
        if not ok then log("LOOK: liberation impossible.") end
    end
end
local function copyLook(h,model)
    if not exists(h) then return nil end
    local actual=vise.native.call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
    if type(actual)~="string" or actual:upper()~=model:upper() then return nil end
    for _,n in ipairs({"MISC::_REQUEST_OUTFIT_COLLECTION","MISC::_RELEASE_OUTFIT_COLLECTION",
        "MISC::_COPY_PED_OUTFIT_TO_COLLECTION","VISE::_LOAD_OUTFIT_COLLECTION",
        "MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION","MISC::_HAS_OUTFIT_REQUEST_LOADED",
        "INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED"}) do
        if not vise.native.resolve(n) then log("LOOK: API absente "..n); return nil end
    end
    local c=vise.native.call("MISC::_REQUEST_OUTFIT_COLLECTION","->i32")
    if type(c)~="number" or c==-1 then return nil end
    local ok,copied=pcall(vise.native.call,"MISC::_COPY_PED_OUTFIT_TO_COLLECTION","h,i32->b",h,c)
    if ok and copied then return c end
    releaseLook(c)
end
local function rememberLook()
    local h=player()
    if not h then return end
    for name,m in pairs(guestModels) do
        local c=copyLook(h,m.key)
        if c then
            releaseLook(remembered[name])
            remembered[name]=c
            log("LOOK: tenue memorisee pour "..name)
            if page then page:set_label("remember","Tenue memorisee ("..name..") / memoriser a nouveau") end
            return
        end
    end
    log("LOOK: copie impossible.")
end
local function clearLook(g)
    releaseLook(g.look)
    g.look=nil
    g.lookReq=nil
end
local function startLook(g)
    g.look=remembered[g.name]
    remembered[g.name]=nil
    if g.look then
        if page then page:set_label("remember","Memoriser ma tenue") end
    else
        local src=vise.native.call("PLAYER::_GET_PARTNER_PED","->h")
        if src~=g.handle and src~=player() then g.look=copyLook(src,g.model) end
    end
    if not g.look or not vise.native.call("VISE::_LOAD_OUTFIT_COLLECTION","i32->b",g.look) then
        clearLook(g)
        log("LOOK: tenue par defaut. Memoriser la tenue avant de changer de personnage.")
    end
end
local function pollLook(g)
    if g.elapsed>=5 then log("LOOK: delai depasse."); return true end
    g.lookReq=g.lookReq or vise.native.call("MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION","i32->h",g.look)
    if not vise.native.call("MISC::_HAS_OUTFIT_REQUEST_LOADED","h->b",g.lookReq) then return false end
    local actual=vise.native.call("ENTITY::GET_ENTITY_MODEL","h->u64",g.handle)
    if type(actual)~="string" or actual:upper()~=g.model:upper() then return true end
    local applied=vise.native.call("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED","h,h,b->b",g.handle,g.lookReq,false)
    log("LOOK: application "..g.name.."="..tostring(applied))
    return true
end
local function guestTick(dt)
    local g=guest
    if not g then return true end
    g.elapsed=g.elapsed+math.min(math.max(dt,0),1)
    if g.req then
        local status,h=vise.native.call("VISE::_CREATE_RESULT","u32->i32,h",g.req)
        if status==1 then
            if g.elapsed>CFG.spawnTimeout and not g.dismiss then g.dismiss=true; log("INVITE_TIMEOUT: requete "..g.req.." ; attente du handle pour nettoyage.") end
            return false
        end
        vise.native.call("VISE::_CREATE_RELEASE","u32->",g.req)
        g.req=nil
        if status~=2 or not valid(h) then guest=nil; log("INVITE_RESULT: etat="..tostring(status).." handle valide="..tostring(valid(h))); return true end
        g.handle=h; g.elapsed=0
        -- Never mutate or delete a playable/persistent story actor even if the host returns one.
        if not exists(h) or protectedActor(h) then
            guest=nil; log("INVITE_PROTECTED: acteur non garanti temporaire ; aucune modification."); return true
        end
        local returnedModel=vise.native.call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
        if type(returnedModel)~="string" or returnedModel:upper()~=g.model:upper() then
            guest=nil; log("INVITE_MODEL_MISMATCH: attendu="..g.model.." obtenu="..tostring(returnedModel).."; acteur laisse intact.")
            return true
        end
        if not g.dismiss and not unsuitable(h) then
            if not pcall(startLook,g) then clearLook(g); log("LOOK: copie refusee.") end
            -- Async spawned peds can remain invisible unless explicitly shown.
            vise.native.call("ENTITY::SET_ENTITY_VISIBLE","h,b->",h,true)
            vise.native.call("ENTITY::SET_ENTITY_ALPHA","h,i32,b->",h,255,false)
            vise.native.call("TASK::TASK_START_SCENARIO_IN_PLACE_HASH","h,u32,i32,b,u32,f32,b->",h,SIT_HASH,120000,true,0,-1.0,false)
            g.sitting=true
            log("INVITE_READY: "..g.name.." modele="..g.model.." ; scenario assis demande.")
        else g.dismiss=true end
    end
    if g.handle then
        if not exists(g.handle) then clearLook(g); guest=nil; return true end
        if protectedActor(g.handle) then
            clearLook(g); guest=nil; log("Invite devenu personnage protege : aucune suppression."); return true
        end
        if g.dismiss or unsuitable(g.handle) or g.elapsed>120 then
            clearLook(g)
            local actual=vise.native.call("ENTITY::GET_ENTITY_MODEL","h->u64",g.handle)
            if type(actual)~="string" or actual:upper()~=g.model:upper() then
                guest=nil; log("INVITE_MODEL_MISMATCH: suppression annulee.")
                return true
            end
            deleteOwned(g.handle)
            if not exists(g.handle) then clearLook(g); guest=nil; return true end
            return false
        elseif g.look then
            local ok,done=pcall(pollLook,g)
            if not ok then log("LOOK: erreur "..tostring(done)) end
            if not ok or done then clearLook(g) end
        end
    end
    return guest==nil
end
-- Only address the tracked boombox. Never retune the player or a vehicle.
local radioAPIs={"AUDIO::GET_NUM_UNLOCKED_RADIO_STATIONS","AUDIO::GET_RADIO_STATION_NAME",
    "AUDIO::_TURN_ENTITY_RADIO_ON","AUDIO::_TURN_ENTITY_RADIO_OFF",
    "AUDIO::_CHANGE_ENTITY_RADIO_STATION","AUDIO::_GET_ENTITY_RADIO_IS_ON",
    "AUDIO::_GET_ENTITY_RADIO_STATION"}
local function radioNote(r,msg)
    r.note=msg
    log("RADIO: "..msg)
    if page then page:set_label("radioPower","Boombox / "..msg) end
end
local function radioOff(r)
    if not r or not r.handle or not exists(r.handle) then return end
    r.check=nil
    local ok,off=pcall(vise.native.call,"AUDIO::_TURN_ENTITY_RADIO_OFF","h,b->b",r.handle,true)
    if ok and off then r.on=false end
    return ok and off
end
local function radioList(r)
    local n=vise.native.call("AUDIO::GET_NUM_UNLOCKED_RADIO_STATIONS","->i32")
    if type(n)~="number" or n<1 or n>256 then return false end
    local seen,stations={},{}
    for i=0,n-1 do
        local h=vise.native.call("AUDIO::GET_RADIO_STATION_NAME","i32->u32",i)
        if h and h~=0 and h~=0x077E9145 and not seen[h] then
            stations[#stations+1]=h; seen[h]=true
        end
    end
    r.stations=stations
    return #stations>0
end
local function radioVolume(r,level)
    if not vise.native.resolve("AUDIO::_SET_ENTITY_RADIO_VOLUME") then return false end
    local ok,changed=pcall(vise.native.call,"AUDIO::_SET_ENTITY_RADIO_VOLUME","h,f32,b->b",r.handle,level/100,true)
    if ok and changed then r.volume=level; return true end
    return false
end
local function radioControl(r,cmd)
    if cmd=="power" and r.on then
        radioNote(r,radioOff(r) and "Eteinte" or "Arret refuse")
        return
    end
    if cmd=="volume" then
        if not r.on then radioNote(r,"Allumer d'abord"); return end
        local v=r.volume%100+25
        radioNote(r,radioVolume(r,v) and ("Volume "..v.."%") or "Volume indisponible")
        return
    end
    if not r.on then
        if not radioList(r) then radioNote(r,"Aucune station"); return end
        if not vise.native.call("AUDIO::_TURN_ENTITY_RADIO_ON","h,b->b",r.handle,true) then
            -- Some emitters need a station before power-on. Retry once.
            local tuned=vise.native.call("AUDIO::_CHANGE_ENTITY_RADIO_STATION","h,u32,b,b->b",r.handle,r.stations[1],true,false)
            if not tuned or not vise.native.call("AUDIO::_TURN_ENTITY_RADIO_ON","h,b->b",r.handle,true) then
                radioOff(r); radioNote(r,"Emetteur refuse"); return
            end
        end
        r.on=true
    end
    local count=#r.stations
    local pick=tonumber(cmd:match("^pick(%d+)$"))
    local delta=cmd=="next" and 1 or cmd=="prev" and -1 or 0
    local idx=pick or ((r.idx-1+delta)%count+1)
    if not r.stations[idx] then radioOff(r); return end
    if not vise.native.call("AUDIO::_CHANGE_ENTITY_RADIO_STATION","h,u32,b,b->b",r.handle,r.stations[idx],true,false) then
        radioOff(r); radioNote(r,"Station refusee"); return
    end
    r.idx=idx
    radioVolume(r,r.volume)
    r.check=1.5
    radioNote(r,"Reglage station "..idx)
end
local function radioCheck(r,dt)
    if not r or not r.check then return end
    r.check=r.check-math.min(dt,0.25)
    if r.check>0 then return end
    r.check=nil
    local on=vise.native.call("AUDIO::_GET_ENTITY_RADIO_IS_ON","h,b->b",r.handle,false)
    local actual=vise.native.call("AUDIO::_GET_ENTITY_RADIO_STATION","h->u32",r.handle)
    log("RADIO: on="..tostring(on).." attendu="..r.stations[r.idx].." obtenu="..tostring(actual))
    if on and actual==r.stations[r.idx] then
        radioNote(r,"Station "..r.idx.."/"..#r.stations)
    else radioNote(r,"Audio non confirme") end
end
local function prepareRadio(c,h)
    if not B.radio then return end
    for _,n in ipairs(radioAPIs) do
        if not vise.native.resolve(n) then log("RADIO: API absente "..n); return end
    end
    local name=B.oldBox and "prop_am_excon_boombox_01a" or "prop_am_radio_01a"
    local model=vise.mm3_64(name)
    if not B.oldBox and not vise.native.call("STREAMING::IS_MODEL_IN_CDIMAGE","u64->b",model) then
        name="prop_am_excon_boombox_01a"; model=vise.mm3_64(name)
    end
    log("RADIO: modele="..name)
    if not vise.native.call("STREAMING::IS_MODEL_IN_CDIMAGE","u64->b",model) then
        log("RADIO: modele absent"); return
    end
    local x,y,z=vise.native.call("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS","h,v3->v3",h,1.65,CFG.distance-1.2,0)
    table.insert(c.props,{x=x,y=y,z=z,key="radio",model=model,idx=1,volume=50,note="Eteinte"})
end
local wheel
local function closeWheel()
    local w=wheel
    wheel=nil
    if w and w.view then pcall(function() w.view:close() end) end
end
local function openWheel(r,first)
    local ui=require("ui_kit")
    if not ui or not ui.wheel or not ui.tick or not ui.is_open or not menuSupported or
        (vise.ui.available and not vise.ui.available()) then return false end
    if not r.stations and not radioList(r) then return false end
    local labels,cmds={},{}
    for i=first,math.min(first+5,#r.stations) do
        table.insert(labels,"Station "..i)
        table.insert(cmds,"pick"..i)
    end
    if #r.stations>6 then
        table.insert(labels,"Suite")
        table.insert(cmds,"page"..(first+6>#r.stations and 1 or first+6))
    end
    table.insert(labels,r.on and "Eteindre" or "Allumer"); table.insert(cmds,"power")
    local w={ui=ui,radio=r}
    for i,v in ipairs(labels) do labels[i]=I.text(v) end
    w.view=ui.wheel(labels,function(i) if wheel==w then w.choice=cmds[i] end end,{title=I.text("Radio du camp")})
    wheel=w
    w.view:open()
    return true
end
local function tickWheel(dt)
    local w=wheel
    w.ui.tick(dt)
    if w.ui.is_open(w.view) and not w.choice then return end
    closeWheel()
    if not w.choice then return end
    local nextPage=tonumber(w.choice:match("^page(%d+)$"))
    if nextPage then openWheel(w.radio,nextPage); return end
    return "radio:"..w.choice
end
local function clean(c)
    closeWheel()
    if c.radio then
        pcall(radioOff,c.radio)
        c.radio=nil
        if page then pcall(function() page:set_label("radioPower","Boombox / marche-arret") end) end
    end
    stopVisual(c)
    local guestDone=true
    if guest then guest.dismiss=true; guestDone=guestTick(0) end
    -- If the player cancels while a spawn is pending, wait for the exact handle.
    local done = poll(c)
    for i = #c.entities,1,-1 do
        deleteOwned(c.entities[i])
        table.remove(c.entities,i)
    end
    if not done or not guestDone then return end
    if c.assetRequested then
        vise.native.call("STREAMING::REMOVE_NAMED_PTFX_ASSET", "u32->", c.asset)
        c.assetRequested = false
    end
    camp = nil
    log("Camp nettoye.")
end
local function begin()
    if camp then return end

    -- Tracked creation is a VISE extension. Fail closed on incompatible loaders.
    if not vise.native.resolve("VISE::_CREATE_OBJECT_TRACKED")
        or not vise.native.resolve("VISE::_CREATE_RESULT")
        or not vise.native.resolve("VISE::_CREATE_RELEASE")
        or not vise.native.resolve("GRAPHICS::_START_PTFX_LOOPED_AT_COORD") then
        log("API de creation suivie/PTFX indisponible : VISE compatible requis.")
        return
    end
    local h = player()
    if not h or unsuitable(h) then log("Choisir un endroit sec, a pied."); return end
    local x,y,z = vise.native.call("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3", h,0,CFG.distance,0)
    local lx,ly,lz = vise.native.call("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS", "h,v3->v3", h,0.9,CFG.distance,0)
    local pit, logs = vise.mm3_64(CFG.pit), vise.mm3_64(CFG.logs)
    if not vise.native.call("STREAMING::IS_MODEL_IN_CDIMAGE", "u64->b", pit)
        or not vise.native.call("STREAMING::IS_MODEL_IN_CDIMAGE", "u64->b", logs) then
        log("Modele absent du jeu (voir configuration)."); return
    end
    camp = {phase="ground", elapsed=0, x=x,y=y,z=z,lx=lx,ly=ly,lz=lz,
        models={pit,logs}, entities={}, index=1, asset=vise.joaat(CFG.asset), owner=h}
    camp.props={}
    local px,py=vise.native.call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
    camp.yaw=facing(x-px,y-py)
    for _,item in ipairs(equipment) do

        local k=item[1]
        if gear["equip_"..k] then
            local model=vise.mm3_64(item[3])

            if vise.native.call("STREAMING::IS_MODEL_IN_CDIMAGE","u64->b",model) then
                local a,b,c=vise.native.call("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS","h,v3->v3",h,item[4],CFG.distance+item[5],0)
                table.insert(camp.props,{x=a,y=b,z=c,key=k,model=model})
            else log("INFO: modele absent "..k) end
        end
    end
    local okRadio,why=pcall(prepareRadio,camp,h)
    if not okRadio then log("RADIO: "..tostring(why)) end
    if gear.mat~=false then
        -- A bedroll assembled from existing props. No native safehouse object.
        for _,piece in ipairs({{"bed","mint_yogamat_unrolled_01a",-3.20,0.65},
            {"blanket","prop_am_blanket_fold_01a",-3.20,-0.19}}) do
            local model=vise.mm3_64(piece[2])
            if not vise.native.call("STREAMING::IS_MODEL_IN_CDIMAGE","u64->b",model) then
                if piece[1]=="bed" then
                    model=vise.mm3_64("prop_am_mat_bamboo_01a")
                    if not vise.native.call("STREAMING::IS_MODEL_IN_CDIMAGE","u64->b",model) then
                        log("BED: tapis absent, repos au feu conserve."); break
                    end
                else break end
            end
            local a,b,c=vise.native.call("ENTITY::GET_OFFSET_FROM_ENTITY_IN_WORLD_COORDS","h,v3->v3",h,piece[3],CFG.distance+piece[4],0)
            table.insert(camp.props,{x=a,y=b,z=c,key=piece[1],model=model})
        end
    end
    log("Recherche d'un sol stable...")
end
local function canInteract(target)
    if not camp or camp.phase~="active" then return false end
    if not vise.native.resolve("CAMERA::IS_SCREEN_FADED_IN") or not vise.native.resolve("ANIMSCENE::_IS_CUTSCENE_PLAYING") then return false end
    if vise.gameui and type(vise.gameui.mission_flag)=="function" then
        local ok,mission=pcall(vise.gameui.mission_flag)
        if ok and mission==true then return false end
    end
    local h=player()
    if not h or h~=camp.owner or unsuitable(h) then return false end
    local x,y,z=vise.native.call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
    local close=absDistance(x,y,z,camp.x,camp.y,camp.z)<=3
    if target then
        local dx,dy=x-target.x,y-target.y
        close=exists(target.handle) and math.abs(z-target.floor)<=1.85 and dx*dx+dy*dy<=target.radius^2
    end
    return close
        and vise.native.call("CAMERA::IS_SCREEN_FADED_IN","->b")
        and not vise.native.call("ANIMSCENE::_IS_CUTSCENE_PLAYING","->b")
end
local function location()
    if not camp or camp.phase~="active" then return nil end
    local h=player()
    if not h then return nil end
    local x,y=vise.native.call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
    local best,min=nil,math.huge
    for _,p in ipairs(camp.props) do
        if p.handle and p.radius then
            local d=(p.x-x)^2+(p.y-y)^2
            if d<min and d<=p.radius^2 and canInteract(p) then best,min=p,d end
        end
    end
    return best
end
local function canRest(target)
    return canInteract(target) and vise.native.resolve("CLOCK::ADD_TO_CLOCK_TIME")
end
local function scenarioIs(h,hash)
    return exists(h) and vise.native.call("PED::IS_PED_USING_SCENARIO_HASH","h,u32->b",h,hash)
end
local function cameraEvent(value)
    if vise.events and type(vise.events.emit)=="function" then
        local ok=pcall(vise.events.emit,"leonida.camp.camera.v1",value)
        return ok
    end
    return false
end
local function cameraStop(r)
    if r and r.camera then cameraEvent(false); r.camera=nil end
end
-- Move the folded blanket, never the player. Ignore standing or stale bone positions.
local function fitPillow(r,dt)
    local p=camp and camp.pillow
    if not p or not r or not r.started or r.target~=camp.bed or r.fitted then return end
    r.fitTime=(r.fitTime or 0)+dt
    if r.fitTime<1.6 then return end
    r.fitted=true
    if not exists(p.handle) or not vise.native.resolve("PED::GET_PED_BONE_COORDS") then return end
    local ok,x,y,z=pcall(vise.native.call,"PED::GET_PED_BONE_COORDS","h,i32,v3->v3",r.actor,0x5226,0,0,0)
    local b=r.target
    if not ok or type(x)~="number" or type(y)~="number" or type(z)~="number" then return end
    local d=math.sqrt((x-b.x)^2+(y-b.y)^2)
    if not (d>0.35 and d<1.30 and z>b.floor and z<b.floor+0.40) then return end
    local height=b.floor+p.base-p.drop+math.min(0.03,math.max(-0.05,z-b.floor-0.14))
    local moved=pcall(vise.native.call,"ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",
        p.handle,x+0.06*(x-b.x)/d,y+0.06*(y-b.y)/d,height,false,false,false,0.0)
    log("BED: ajustement coussin "..tostring(moved))
end
local function cameraTick(r,dt)
    if not B.cinema then cameraStop(r); return end
    if not r or not r.actor or not r.target or r.target.key~="bed" then return end
    local mode=(r.phase=="anim" and r.observed>=1.5) or r.phase=="out"
    mode=mode and "sleep" or r.hash==PHONE and "phone" or "lounge"
    if not r.camera then
        local p=r.target
        local msg=string.format("%d,%d,%d,%d",math.floor(p.x*100),math.floor(p.y*100),
            math.floor(p.floor*100),math.floor(p.yaw*10000))
        if cameraEvent(msg) then r.camera=0; r.cameraMode=nil end
    else
        r.camera=r.camera+dt
        if r.camera>=0.35 then cameraEvent(true); r.camera=0 end
    end
    if r.camera and r.cameraMode~=mode and cameraEvent(mode) then r.cameraMode=mode end
end
stopRest=function()
    cameraStop(rest)
    local r=rest
    rest=nil
    if not r or not r.actor or not vise.native.available() then return end
    local g=r.shared
    if g and g==guest and g.drinking then
        g.drinking=false
        pcall(function()
            if g.dismiss or not canInteract() or not exists(g.handle) or protectedActor(g.handle)
                or unsuitable(g.handle) or not scenarioIs(g.handle,DRINK) then return end
            local actual=vise.native.call("ENTITY::GET_ENTITY_MODEL","h->u64",g.handle)
            if type(actual)~="string" or actual:upper()~=g.model:upper() then return end
            vise.native.call("TASK::CLEAR_PED_TASKS","h,b->",g.handle,false)
            vise.native.call("TASK::TASK_START_SCENARIO_IN_PLACE_HASH","h,u32,i32,b,u32,f32,b->",g.handle,SIT_HASH,120000,true,0,-1.0,false)
        end)
    end
    -- Clear only our exact scenario, and never during a cutscene or on another player.
    pcall(function()
        if player()==r.actor and not unsuitable(r.actor)
            and not vise.native.call("ANIMSCENE::_IS_CUTSCENE_PLAYING","->b")
            and scenarioIs(r.actor,r.hash or SLEEP_HASH) then
            vise.native.call("TASK::CLEAR_PED_TASKS","h,b->",r.actor,false)
        end
    end)
end
local function pose(r,ms)
    local p=r.target
    if not p then
        vise.native.call("TASK::TASK_START_SCENARIO_IN_PLACE_HASH","h,u32,i32,b,u32,f32,b->",r.actor,r.hash,ms,true,0,-1.0,false)
        return true
    end
    if not vise.native.resolve("TASK::TASK_START_SCENARIO_AT_POSITION") then
        log("INFO: Pose indisponible. Choisir Sans animation pour dormir.")
        return false
    end
    local seat=p.key=="chair"
    local offset=seat and CFG.chairForward or 0
    local x,y=p.x-math.sin(p.yaw)*offset,p.y+math.cos(p.yaw)*offset
    local z=p.floor+(seat and (CFG.chairHeight+(B.raised and 0.06 or 0)) or CFG.bedHeight)
    local ok,err=pcall(vise.native.call,"TASK::TASK_START_SCENARIO_AT_POSITION",
        "h,u32,v3,f32,i32,b,b,u32,f32,b->",r.actor,r.hash,x,y,z,p.yaw,ms,true,r.hash==LEAN or r.hash==SLEEP_HASH or r.reposition==true,0,-1.0,false)
    log("POSE: "..p.key.." scenario="..r.hash.." x="..x.." y="..y.." yaw="..p.yaw.." z="..z.." result="..tostring(ok or err))
    return ok
end
local function timedSleep(hours,target)
    log("SLEEP: repos minute, "..hours.." h")
    rest={phase="wait",elapsed=0,hours=hours,simple=true,target=target}
    setOpen(false)
end
local function beginRest(hours,simple)
    if rest then return end
    local target=nearBed and spot or nil

    if not canRest(target) then log("Repos refuse : hors zone ou horloge indisponible."); return end
    if simple then timedSleep(hours,target); return end

    for _,native in ipairs({target and "TASK::TASK_START_SCENARIO_AT_POSITION" or "TASK::TASK_START_SCENARIO_IN_PLACE_HASH","PED::IS_PED_USING_SCENARIO_HASH","PED::IS_PED_USING_ANY_SCENARIO","TASK::CLEAR_PED_TASKS"}) do
        if not vise.native.resolve(native) then
            log("INFO: Animation indisponible. Choisir Sans animation.")
            return
        end
    end
    local h=player()
    if vise.native.call("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",h,false) then log("Terminer l'animation actuelle avant le repos."); return end
    -- Finite scenario means the game can recover even if the host unloads.
    rest={phase="anim",elapsed=0,hours=hours,actor=h,observed=0,started=false,target=target,hash=target and PILLOW or SLEEP_HASH}
    if not pose(rest,15000) then rest=nil; log("SLEEP: pose impossible, heure inchangee."); return end
    setOpen(false)
end
local function pauseAtCamp(mode)
    local shared=mode=="together" or mode=="drink"
    local target=not shared and spot or nil
    if rest or not canInteract(target) then return end
    if not shared and (not target or (target.key=="chair")~=(mode=="chair")) then return end
    local h=player()
    if not h or not vise.native.resolve("PED::IS_PED_USING_ANY_SCENARIO")
        or (shared and not vise.native.resolve("TASK::TASK_START_SCENARIO_IN_PLACE_HASH"))
        or not vise.native.resolve("PED::IS_PED_USING_SCENARIO_HASH")
        or not vise.native.resolve("TASK::CLEAR_PED_TASKS")
        or vise.native.call("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",h,false) then return end
    local hash=mode=="chair" and CHAIR or mode=="phone" and PHONE or mode=="drink" and DRINK or shared and SIT_HASH or LOUNGE
    if shared then
        local g=guest
        if not g or g.dismiss or not exists(g.handle) or protectedActor(g.handle) or unsuitable(g.handle) then return end
        local actual=vise.native.call("ENTITY::GET_ENTITY_MODEL","h->u64",g.handle)
        if type(actual)~="string" or actual:upper()~=g.model:upper() then return end
        local gx,gy,gz=vise.native.call("ENTITY::GET_ENTITY_COORDS","h,b->v3",g.handle,true)
        if absDistance(gx,gy,gz,camp.x,camp.y,camp.z)>5 then return end
        if mode=="drink" and scenarioIs(g.handle,SIT_HASH) then
            vise.native.call("TASK::CLEAR_PED_TASKS","h,b->",g.handle,false)
            vise.native.call("TASK::TASK_START_SCENARIO_IN_PLACE_HASH","h,u32,i32,b,u32,f32,b->",g.handle,DRINK,90000,true,0,-1.0,false)
            g.drinking=true
        end
        g.elapsed=0
        g.round=g.round==1 and 2 or 1
    end
    rest={phase="pause",actor=h,hash=hash,elapsed=0,target=target,shared=shared and guest or nil}
    if not pose(rest,90000) then rest=nil; return end
    log("CAMP: "..mode)
end
-- Only the fire opens this kitchen. Keep ingredients until cooking completes.
local recipes={
    {key="grilled",label="Legumes grilles",energy=15},
    {key="papillote",label="Papillote",energy=30}
}
local EAT=0xA399EA23 -- stand_eat_handheldfood

local function staminaRoom(h)
    local ok,cur=pcall(vise.native.call,"PED::_GET_PED_STAMINA","h->f32",h)
    local valid,cap=pcall(vise.native.call,"PED::_GET_PED_MAX_STAMINA","h->f32",h)
    if ok and valid and type(cur)=="number" and type(cap)=="number" and cur>=0 and cap>0 and cap<100000 then
        return math.max(0,cap-cur)
    end
end
local function startMeal(mode,i)
    local r=recipes[i]
    if rest or not r or not canInteract() then return end
    if gear.blocked then log("INFO: Stockage bloque.") return end
    local h=camp.owner
    if mode=="cook" then

        if (gear[r.key] or 0)>=1000000 then log("INFO: Stock plein.") return end
        rest={phase="cook",elapsed=0,recipe=r}
        return
    end
    if not owns(r.key) then log("INFO: Aucune portion.") return end
    for _,name in ipairs({"PED::_GET_PED_STAMINA","PED::_GET_PED_MAX_STAMINA","PED::CHANGE_PED_STAMINA",
        "TASK::TASK_START_SCENARIO_IN_PLACE_HASH","PED::IS_PED_USING_ANY_SCENARIO",
        "PED::IS_PED_USING_SCENARIO_HASH","TASK::CLEAR_PED_TASKS"}) do
        if not vise.native.resolve(name) then log("INFO: Repas indisponible sur cette version.") return end
    end
    local room=staminaRoom(h)
    if not room or room<=0 then log("INFO: Endurance pleine ou indisponible.") return end
    if vise.native.call("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",h,false) then log("INFO: Terminer l'action en cours.") return end
    rest={phase="eat",elapsed=0,actor=h,hash=EAT,recipe=r,observed=0}
    local ok=pcall(pose,rest,12000)
    if not ok then stopRest();log("INFO: Animation indisponible.") end
end
local function mealTick(r,dt)
    if not canInteract() or gear.blocked then stopRest();return end
    local dish=r.recipe
    if r.phase=="cook" then
        if r.elapsed<4 then return end
        stopRest()

        local d=duplicate(gear)

        d[dish.key]=(d[dish.key] or 0)+1
        if storeGear(d) then log("INFO: "..dish.label.." en stock. Cuisiner > Manger.")
        else log("INFO: Sauvegarde impossible, repas annule.") end
        return
    end
    if not scenarioIs(r.actor,EAT) then
        if r.started or r.elapsed>=4 then stopRest();log("INFO: Repas interrompu, portion conservee.") end
        return
    end
    r.started=true;r.observed=r.observed+dt
    if r.observed<3 then return end
    local room=staminaRoom(r.actor)
    stopRest()
    if not room or room<=0 or not owns(dish.key) then log("INFO: Portion conservee.") return end
    local old=gear
    local d=duplicate(old);d[dish.key]=d[dish.key]-1
    if not storeGear(d) then log("INFO: Sauvegarde impossible, repas annule.") return end
    local ok,applied=pcall(vise.native.call,"PED::CHANGE_PED_STAMINA","h,f32->b",r.actor,math.min(room,dish.energy))
    if ok and applied==true then log("INFO: "..dish.label.." / endurance recuperee.")
    elseif storeGear(old) then log("INFO: Endurance refusee, portion restituee.")
    else log("INFO: Erreur de restitution. Verifier le stock.") end
end
-- Keep the camera and mat through a change of scenario. Clear only our own pose.
local function changeBedPose(hash)
    local r=rest
    if not r or r.phase~="pause" or not r.started or not nearBed or r.target~=spot
        or (r.hash~=PHONE and r.hash~=LOUNGE) or r.actor~=player() or not canInteract(spot)
        or not scenarioIs(r.actor,r.hash) then return end
    if not hash then return end
    vise.native.call("TASK::CLEAR_PED_TASKS","h,b->",r.actor,false)
    r.phase="changing";r.nextHash=hash;r.missing=0
    r.started=false;r.elapsed=0;r.observed=0;r.fitted=false;r.fitTime=0
end
-- Le scenario est deja actif. Ne pas interrompre la pose pour en demander une autre.
local function sleepLying(hours)
    local r=rest
    if not r or r.phase~="pause" or not r.started or not nearBed or r.target~=spot
        or (r.hash~=PHONE and r.hash~=LOUNGE) or r.actor~=player()
        or not canRest(spot) or not scenarioIs(r.actor,r.hash) then
        log("SLEEP: confirmation refusee, verifier pose, tapis et horloge.")
        return
    end
    r.phase="anim"; r.hours=hours; r.elapsed=0; r.observed=0; r.missing=0
    log("SLEEP: pose conservee "..r.hash.." duree "..hours.." h")
end
local function restTick(dt)
    if not rest then return end
    if rest.phase~="in" and pressed("ESCAPE") then
        local food=rest.recipe;stopRest(); log(food and "INFO: Preparation annulee." or "Repos annule."); return
    end
    local delta=math.min(math.max(dt,0),0.25)
    rest.elapsed=rest.elapsed+delta
    if rest.phase=="cook" or rest.phase=="eat" then mealTick(rest,delta);return end
    if rest.phase=="in" then if rest.elapsed>=0.5 then rest=nil end; return end
    if rest.phase=="changing" then
        if not canInteract(rest.target) or rest.actor~=player() or rest.elapsed>=2.5 then stopRest();return end
        if vise.native.call("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",rest.actor,false) then
            if not scenarioIs(rest.actor,rest.hash) then rest.actor=nil;stopRest() end
            return
        end
        rest.hash=rest.nextHash;rest.nextHash=nil;rest.elapsed=0;rest.reposition=true
        rest.phase="pause"
        if not pose(rest,90000) then stopRest() end
        return
    end
    if not canInteract(rest.target) or (rest.phase~="pause" and not canRest(rest.target)) then stopRest(); log("Repos annule : heure non modifiee."); return end
    if rest.simple and vise.native.resolve("PED::IS_PED_USING_ANY_SCENARIO")
        and vise.native.call("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",camp.owner,false) then
        stopRest(); log("SLEEP: action en cours, repos minute annule."); return
    end
    if rest.phase=="wait" then
        if rest.elapsed>=2 then rest.phase,rest.elapsed="out",0 end
        return
    end
    local playing=rest.simple or scenarioIs(rest.actor,rest.hash or SLEEP_HASH)
    -- Ignorer une lecture manquante sans avancer le delai de sommeil.
    if rest.started and rest.target and rest.target.key=="bed" and not rest.simple then
        if playing then
            rest.missing=0
        else
            rest.missing=(rest.missing or 0)+delta
            local other=vise.native.call("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",rest.actor,false)
            if not other and rest.missing<0.6 then
                rest.elapsed=math.max(0,rest.elapsed-delta)
                return
            end
            log("SLEEP: pose perdue phase="..rest.phase.." autre="..tostring(other))
            stopRest()
            log("INFO: Repos interrompu. Heure inchangee. Essayer Sans animation.")
            return
        end
    end
    if rest.phase=="pause" then
        if playing then rest.started=true end
        if (rest.hash==CHAIR or rest.hash==LEAN) and not playing and not rest.started and rest.elapsed>=3 then
            if not vise.native.call("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",rest.actor,false) then
                if rest.hash==CHAIR then
                    rest.hash=LEAN; rest.elapsed=0
                    if pose(rest,90000) then return end
                end
                rest.hash=SIT_HASH; rest.elapsed=0
                local p=rest.target
                local ok=pcall(vise.native.call,"TASK::TASK_START_SCENARIO_AT_POSITION",
                    "h,u32,v3,f32,i32,b,b,u32,f32,b->",rest.actor,SIT_HASH,
                    p.x-math.sin(p.yaw)*0.65,p.y+math.cos(p.yaw)*0.65,p.floor,p.yaw,90000,true,true,0,-1.0,false)
                log("POSE: chaise refusee, assise au sol="..tostring(ok))
                if not ok then stopRest() end
                return
            end
        end
        if (rest.shared and (guest~=rest.shared or guest.dismiss)) or rest.elapsed>=90
            or (not playing and (rest.started or rest.elapsed>=4)) then stopRest() end
        return
    end
    if rest.phase=="anim" then
        if playing then
            if not rest.started then rest.started=true; log("SLEEP: scenario detecte, attente de 5 s avant fondu.")
            else rest.observed=rest.observed+delta end
        elseif rest.started then stopRest(); log("SLEEP: interruption avant fondu.") return end
        if rest.observed>=5 then rest.phase,rest.elapsed="out",0
        elseif rest.target and not rest.started and rest.hash==PILLOW and rest.elapsed>=5 then
            if vise.native.call("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",rest.actor,false) then
                stopRest(); log("SLEEP: autre scenario, annulation."); return
            end
            rest.hash=SLEEP_HASH; rest.elapsed=0
            log("SLEEP: seconde tentative sur le tapis.")
            if not pose(rest,15000) then stopRest() end
        elseif rest.target and not rest.started and rest.elapsed>=5 then
            if vise.native.call("PED::IS_PED_USING_ANY_SCENARIO","h,b->b",rest.actor,false) then
                stopRest(); log("SLEEP: autre scenario, annulation.")
            else
                stopRest(); log("SLEEP: poses refusees, heure inchangee. Choisir Sans animation.")
            end
        elseif rest.elapsed>=10 then stopRest(); log("INFO: Animation refusee. Essayez Sans animation.") end
        return
    end
    if not playing then stopRest(); log("Animation interrompue : heure non modifiee."); return end
    if rest.elapsed>=0.5 then
        local hours=rest.hours
        log("SLEEP: avance horloge +"..hours.." h")
        vise.native.call("CLOCK::ADD_TO_CLOCK_TIME","i32,i32,i32->",hours,0,0)
        stopRest()
        rest={phase="in",elapsed=0}
        log("Repos termine : "..hours.." h.")
        log("INFO: Repos termine ("..hours.." h).")
    end
end
local function currentLead()
    if not vise.native.resolve("PLAYER::_GET_PLAYER_CHARACTER_HASH") or not vise.native.resolve("PLAYER::GET_PLAYER_INDEX") then return nil end
    local idx=vise.native.call("PLAYER::GET_PLAYER_INDEX","->i32")
    if type(idx)~="number" or idx<0 then return nil end
    local hash=vise.native.call("PLAYER::_GET_PLAYER_CHARACTER_HASH","i32->u32",idx)
    for name,model in pairs(guestModels) do if hash==model.character then return name end end
    return nil
end
local inviteNatives={"VISE::_CREATE_PED_TRACKED","VISE::_CREATE_RESULT","VISE::_CREATE_RELEASE",
    "STREAMING::IS_MODEL_IN_CDIMAGE","STREAMING::IS_MODEL_A_PED","PED::IS_PED_A_PLAYER",
    "PLAYER::_GET_PARTNER_PED","PERSCHAR::_GET_PERSCHAR_INDEX_FROM_PED_INDEX","PERSCHAR::_IS_PERSISTENT_CHARACTER_VALID",
    "TASK::TASK_START_SCENARIO_IN_PLACE_HASH","ENTITY::GET_ENTITY_MODEL","ENTITY::SET_ENTITY_VISIBLE","ENTITY::SET_ENTITY_ALPHA"}
local function invite(name)
    if guest then log("INVITE_BUSY: renvoyer l'invite actuel."); return end
    if rest or not guestModels[name] or not canInteract() then log("INVITE_CONTEXT: camp actif, a moins de 3 m, a pied, hors cinematique/mission."); return end
    for _,native in ipairs(inviteNatives) do
        if not vise.native.resolve(native) then log("INVITE_API_MISSING: "..native); return end
    end
    local model=guestModels[name].key
    local h=player()
    local own=vise.native.call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
    local lead=currentLead()
    log("INVITE_CHECK: nom="..name.." model="..model.." lead="..tostring(lead).." joueur="..tostring(own))
    if lead==name or (type(own)=="string" and own:upper()==model:upper()) then
        log("INVITE_SELF: choisir l'autre personnage."); return
    end
    if not lead and type(own)~="string" then log("INVITE_ID_UNKNOWN: identite du joueur non verifiable."); return end
    local present=vise.native.call("STREAMING::IS_MODEL_IN_CDIMAGE","u64->b",model)
    local isPed=vise.native.call("STREAMING::IS_MODEL_A_PED","u64->b",model)
    log("INVITE_MODEL: cdimage="..tostring(present).." ped="..tostring(isPed))
    if not present or not isPed then log("INVITE_MODEL_UNAVAILABLE: "..model); return end
    local px,py,pz=vise.native.call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
    local dx,dy=camp.x-px,camp.y-py
    local length=math.sqrt(dx*dx+dy*dy)
    if length<0.7 then log("INVITE_POSITION: reculez du feu."); return end
    local x,y=camp.x+dx/length*2.0,camp.y+dy/length*2.0
    local z=ground(x,y,camp.z)
    if not z then log("INVITE_GROUND: sol non disponible."); return end
    -- Heading zero is north. Face the player across the fire.
    local angle=math.atan2 and math.atan2(dx,-dy) or math.atan(dx,-dy)
    local heading=math.deg(angle)%360
    local req=vise.native.call("VISE::_CREATE_PED_TRACKED","u64,v3,f32->u32",model,x,y,z+0.1,heading)
    log("INVITE_REQUEST: "..tostring(req))
    if not req or req==0 then log("INVITE_REFUSED: demande VISE refusee, verifier version/chargeur et vise.log."); return end
    guest={req=req,name=name,model=model,elapsed=0}
end

-- GameUI groups are native title prompts. A positive slot (1-based)
-- consumes the group. 0 means no selection; false/nil with a reason is an error.
-- No keyboard/mouse/manette backend is needed for contextual interaction.
local function uiAvailable()
    local ui=vise.gameui
    if not ui or type(ui.group)~="function" or type(ui.group_poll)~="function" or type(ui.group_close)~="function" then return nil,"API group absente" end
    if type(ui.available)=="function" then
        local ok,available=pcall(ui.available)
        if not ok or not available then return nil,"bridge indisponible" end
    end
    return ui
end
local function currentGeneration(ui)
    if not ui or type(ui.generation)~="function" then return nil end
    local ok,g=pcall(ui.generation)
    return ok and g or nil
end
local function uiError(reason)
    reason=tostring(reason or "sans detail")
    if context.lastError~=reason then log("GAMEUI: "..reason.." ; utiliser les raccourcis directs."); context.lastError=reason end
    context.wait=1
end
closeContext=function(reason)
    context.stage="prompt"
    if not context.id then return end
    local raw=vise.gameui
    local gen=currentGeneration(raw)
    if gen~=nil and context.generation~=nil and gen~=context.generation then
        context.id=nil; context.closing=false; return
    end
    local ui=uiAvailable()
    if not ui then context.closing=true; return end
    local ok,closed,why=pcall(ui.group_close,context.id)
    if ok and (closed==true or why=="not_found") then
        context.id=nil; context.closing=false
    else
        context.closing=true
        uiError("fermeture differee ("..tostring(why or closed)..")")
    end
end

-- Leonida Rest : commandes partagees par les deux editions
local function restChoices(phone)
    return {"Dormir","Se relever",phone and "Ranger le telephone" or "Telephone"}
end
local function restDuration(label)
    return {label,"Retour","- 1 h","+ 1 h"}
end
local function restAdjust(hours,increase)
    return (hours+(increase and 0 or -2))%12+1
end
local chosenHours=6
local function wakeLabel()
    if not vise.native.resolve("CLOCK::GET_CLOCK_HOURS") or not vise.native.resolve("CLOCK::GET_CLOCK_MINUTES") then return "Dormir "..chosenHours.." h" end
    local ok,h=pcall(vise.native.call,"CLOCK::GET_CLOCK_HOURS","->i32")
    local good,m=pcall(vise.native.call,"CLOCK::GET_CLOCK_MINUTES","->i32")
    if ok and good and type(h)=="number" and type(m)=="number" and h>=0 and h<24 and m>=0 and m<60 then
        return string.format("Dormir %d h (~%02d:%02d)",chosenHours,(h+chosenHours)%24,m)
    end
    return "Dormir "..chosenHours.." h"
end
local function groupSpec(stage)

    if stage=="talk" and rest and rest.shared then
        return {"On reste encore ?","Tu te souviens de nous ?","Un projet pour demain ?","Retour"},
            {"show:stay","show:memory","show:day","show:cancel"},"Au coin du feu"
    elseif rest and rest.shared and (stage=="stay" or stage=="memory" or stage=="day") then
        local answers={
            stay={"Oui. On a enfin du temps pour nous.","Encore un peu. Viens plus pres."},
            memory={"Notre premiere viree ? Tu avais rate la sortie.","Tu avais promis une nuit tranquille. Enfin !"},
            day={"La plage au lever du soleil. Toi et moi.","Demain, je conduis. Tu choisis la route."}
        }
        local who=rest.shared.name=="jason" and "Jason" or "Lucia"
        return {"Continuer","Profiter du calme","Se relever"},{"show:talk","show:cancel","cancel_rest"},
            who.." - "..answers[stage][rest.shared.round or 1]
    elseif stage=="simple" or stage=="lying" or stage=="sleep" then
        local prefix=stage=="lying" and "nap" or stage
        local back=stage=="lying" and "show:cancel" or stage=="simple" and "close" or nearBed and "show:bed" or "show:root"
        if stage=="lying" then
            return restDuration(wakeLabel()),{"nap:"..chosenHours,back,"less","more"}
        end
        return {wakeLabel(),"+ 1 h","- 1 h","Retour"},
            {prefix..":"..chosenHours,"more","less",back}
    elseif stage=="bed" then
        return {"Repos allonge","Consulter le telephone","Dormir","Retour"},{"pause:rest","pause:phone","show:sleep","close"}
    elseif stage=="kitchen" then
        return {"Legumes grilles","Papillote","Manger","Retour"},
            {"cook:1","cook:2","show:meals","close"}
    elseif stage=="meals" then
        return {"Legumes grilles x"..(gear.grilled or 0),"Papillote x"..(gear.papillote or 0),"Retour"},
            {"eat:1","eat:2","show:kitchen"}
    elseif stage=="social" and guest then
        local who=guest.name=="jason" and "Jason" or "Lucia"
        return {"On se pose ?","Prendre un verre","Se dire au revoir","Retour"},
            {"pause:together","pause:drink","dismiss","show:root"},"Avec "..who
    elseif stage=="root" then
        return {"Dormir",guest and (guest.name=="jason" and "Avec Jason" or "Avec Lucia") or "Inviter", "Retirer le feu","Fermer"},
            {"show:sleep",guest and "show:social" or "show:invite","remove","close"}
    elseif stage=="invite" then
        return {"Inviter Lucia","Inviter Jason","Fermer","Retour"},{"invite:lucia","invite:jason","close","show:root"}
    elseif stage=="cancel" then
        if rest and rest.phase=="cook" then return {"Annuler la cuisson"},{"cancel_rest"} end
        if rest and rest.phase=="eat" then return {"Annuler le repas"},{"cancel_rest"} end
        if rest and rest.phase=="pause" then
            if (rest.hash==LOUNGE or rest.hash==PHONE) and rest.target and rest.target.key=="bed" then
                return restChoices(rest.hash==PHONE),
                    {"show:lying","cancel_rest",rest.hash==PHONE and "bed:rest" or "bed:phone"}
            end
            if rest.shared then return {"Se relever","Discuter"},{"cancel_rest","show:talk"},"Un moment a deux" end
            if rest.target and rest.target.key=="chair" then return {"Se relever"},{"cancel_rest"} end
            return {"Se relever"},{"cancel_rest"},"Au camp"
        end
        return {"Annuler le repos"},{"cancel_rest"}
    end
    if spot and spot.key=="radio" then
        if stage=="radio" then
            return {spot.on and "Eteindre" or "Allumer","Station suivante","Station precedente","Reglages"},
                {"radio:power","radio:next","radio:prev","show:volume"},"Boombox / "..spot.note
        elseif stage=="volume" then
            return {"Changer le volume","Retour","Fermer"},{"radio:volume","show:radio","close"},spot.note
        end
        return {"Boombox","Roue des stations","Interagir avec le feu"},{"show:radio","radio:wheel","show:root"}
    end
    if spot and spot.key=="chair" then
        if nearCamp then
            return {"S'asseoir face au feu","Interagir avec le feu","Cuisiner"},{"pause:chair","show:root","show:kitchen"}
        end
        return {"S'asseoir face au feu"},{"pause:chair"}
    end
    if nearBed then
        local labels={"Se reposer","Sans animation","Options du couchage"}
        local actions={"pause:rest","show:simple","show:bed"}
        if nearCamp then labels[4]="Interagir avec le feu"; actions[4]="show:root" end
        return labels,actions
    end
    return {"Interagir avec le feu","Cuisiner"},{"show:root","show:kitchen"}
end
local function contextTick(dt,allowed)
    local ui,why=uiAvailable()
    local gen=currentGeneration(vise.gameui)
    if context.id and gen~=nil and context.generation~=nil and gen~=context.generation then
        context.id=nil; context.closing=false; context.stage="prompt"
        log("GAMEUI: nouveau bridge, anciens identifiants abandonnes.")
    end
    context.wait=math.max(0,context.wait-math.min(math.max(dt,0),1))
    if context.closing then
        if context.wait==0 then closeContext("retry") end
        return nil
    end
    if not allowed or not B.gameUI or menu.open then closeContext("hors contexte"); return nil end
    local desired=rest and (rest.phase~="in" and "cancel" or nil) or context.stage
    if rest and (rest.phase=="changing" or (rest.phase=="pause" and rest.target and rest.target.key=="bed" and not rest.started)) then closeContext("changement de pose");return nil end
    if rest and rest.phase=="in" then closeContext("reveil"); return nil end
    -- Confirmer puis annuler occupent la meme position du groupe GameUI.
    if rest and rest.target and rest.target.key=="bed" and rest.hours and not rest.cancelReady then
        local held=pad("A",true) or pad("B",true) or pad("X",true) or pad("Y",true)
        if vise.input.is_down then
            for _,key in ipairs({"SPACE","ENTER","E","F","R","CTRL"}) do
                local ok,v=pcall(vise.input.is_down,key)
                if ok and v then held=true;break end
            end
        end
        if held or rest.elapsed<0.8 then return nil end
        rest.cancelReady=true
    end
    if not ui then
        if context.id then closeContext("bridge indisponible") end
        if context.wait==0 then uiError(why) end
        return nil
    end
    local chatting=context.stage=="talk" or context.stage=="stay" or context.stage=="memory" or context.stage=="day"
    local lying=context.stage=="lying"
    if rest and desired=="cancel" and not (lying and (rest.hash==LOUNGE or rest.hash==PHONE) and rest.phase=="pause") and context.stage~="cancel" and not (chatting and rest.shared) then
        closeContext("repos")
        context.stage="cancel"
        context.wait=math.max(context.wait,0.4)
    elseif not rest and (context.stage=="cancel" or chatting or lying) then
        closeContext("repos termine")
        context.wait=math.max(context.wait,0.4)
    end
    if context.closing then return nil end
    if context.wait>0 then return nil end
    if context.id then
        local ok,slot,err=pcall(ui.group_poll,context.id)
        if ok and type(slot)=="number" and slot==0 then
            context.age=context.age+math.min(math.max(dt,0),1)
            if context.age>25 then closeContext("expiration"); context.wait=0.25 end
            return nil
        end
        if ok and type(slot)=="number" and slot>=1 and slot<=#context.actions and slot==math.floor(slot) then
            local action=context.actions[slot]
            local oldStage=context.stage
            context.id=nil; context.closing=false; context.stage="prompt"
            context.wait=0.35
            if action=="more" or action=="less" then
                chosenHours=restAdjust(chosenHours,action=="more")
                context.stage=oldStage;context.wait=0.15;return nil
            end
            if action:sub(1,5)=="show:" then context.stage=action:sub(6); return nil end
            if action=="close" then context.wait=1.5; return nil end
            return action
        end
        if ok and err=="not_found" then
            context.id=nil; context.stage="prompt"; context.wait=0.5
        else
            closeContext("erreur poll")
            uiError("poll: "..tostring(err or slot))
        end
        return nil
    end
    local labels,actions,heading=groupSpec(context.stage)
    for i,v in ipairs(labels) do labels[i]=I.text(v) end
    local ok,id,err=pcall(ui.group,I.text(heading or ""),labels)
    if not ok or type(id)~="number" or id<=0 or id~=math.floor(id) then
        uiError("group: "..tostring(err or id)); return nil
    end
    if context.lastError then log("GAMEUI: interaction retablie.") end
    context.lastError=nil
    context.id=id; context.generation=gen; context.actions=actions; context.age=0
    if not context.logged then log("GAMEUI: interactions natives actives (groupe "..id..")."); context.logged=true end
    return nil
end
local function diagnostics()
    local ui,why=uiAvailable()
    local status="indisponible"
    if vise.gameui and type(vise.gameui.status)=="function" then
        local ok,v=pcall(vise.gameui.status); if ok then status=tostring(v) end
    end
    if vise.native.available() then
        for _,n in ipairs(radioAPIs) do log("RADIO: "..n.."="..tostring(vise.native.resolve(n)~=nil)) end
        log("RADIO: "..tostring(camp and camp.radio and camp.radio.note or "poste absent"))
    end
    log("DIAG: equipement="..tostring(spot and spot.key).." action="..tostring(rest and rest.phase))
    if vise.native.available() then
        for _,n in ipairs({"TASK::TASK_START_SCENARIO_AT_POSITION","ENTITY::SET_ENTITY_HEADING","ENTITY::SET_ENTITY_COLLISION","CLOCK::ADD_TO_CLOCK_TIME"}) do
            log("DIAG: "..n.."="..tostring(vise.native.resolve(n)~=nil))
        end
    end
    log("DIAG: v0.20.0 gameui="..tostring(ui~=nil).." status="..status.." raison="..tostring(why).." generation="..tostring(currentGeneration(vise.gameui)))
    if not vise.native.available() then log("DIAG: natives indisponibles."); return end
    for _,n in ipairs(inviteNatives) do log("DIAG: "..n.."="..tostring(vise.native.resolve(n)~=nil)) end
    log("DIAG: personnage="..tostring(currentLead()).." camp="..tostring(camp and camp.phase).." proximite="..tostring(nearCamp).." interaction="..tostring(B.gameUI))
    if vise.gameui and type(vise.gameui.mission_flag)=="function" then
        local ok,flag=pcall(vise.gameui.mission_flag); log("DIAG: mission_flag="..tostring(ok and flag))
    end
    for name,m in pairs(guestModels) do
        local ok,ped=pcall(vise.native.call,"STREAMING::IS_MODEL_A_PED","u64->b",m.key)
        log("DIAG: "..name.." "..m.name.." "..m.key.." ped="..tostring(ok and ped))
    end
end
-- Bedding is always queued last. A rejected request must not cost the whole camp.
local function skipOptionalProp(c)
    local p=c.props[c.index-2]
    if p and p.key=="radio" then
        table.remove(c.props,c.index-2)
        table.remove(c.models,c.index)
        c.elapsed=0
        if c.index>#c.models then c.phase="ignite" end
        log("RADIO: creation refusee, camp conserve.")
        return true
    end
    if not p or (p.key~="bed" and p.key~="blanket") then return false end
    if p.key=="bed" and not p.retried then
        local alt=vise.mm3_64("prop_am_mat_bamboo_01a")
        if alt~=p.model and vise.native.call("STREAMING::IS_MODEL_IN_CDIMAGE","u64->b",alt) then
            p.retried=true; p.model=alt; c.models[c.index]=alt; c.elapsed=0
            log("BED: essai de la natte de secours.")
            return true
        end
    end
    if p.key=="bed" then c.bed=nil end
    c.phase,c.elapsed="ignite",0
    log("BED: creation refusee "..p.key..", feu conserve.")
    return true
end
local function step(dt)
    noticeTime=math.max(0,noticeTime-dt)
    if menu.open then refreshOptions() end
    local action=pendingMenuAction
    pendingMenuAction=nil
    if not vise.native.available() then closeWheel(); nearCamp=false; closeContext("natives indisponibles"); stopRest(); return end
    local previous=I.code
    I.update(dt)
    if previous~=I.code then
        closeWheel()
        closeContext("language")
        context.wait=0.4
    end
    nearCamp=canInteract()
    local focus=location()
    if rest then focus=rest.target end
    if spot~=focus and not rest then closeContext("equipement") end
    spot=focus
    nearBed=spot~=nil and spot.key=="bed"
    if not action and not rest then
        local direct=not menu.open and not wheel and shortcut()
        if direct=="settings" and menuSupported then setOpen(true)
        elseif direct=="create" or direct=="remove" then action=direct
        elseif menuSupported and (not vise.ui.available or vise.ui.available()) then action=menuInput()
        else
            if menu.open then setOpen(false) end
            if B.hotkeys then
                if pressed(B.removeKey) then action="remove" elseif pressed(B.createKey) then action="create" end
            end
        end
    end
    if pendingMenuAction then action=pendingMenuAction;pendingMenuAction=nil end

    local companion=guest and guest.handle
    if context.companion~=companion then
        context.companion=companion
        closeContext("invite")
    end
    if wheel then
        if action or menu.open or spot~=wheel.radio or not canInteract(wheel.radio) then closeWheel()
        else
            local ok,cmd=pcall(tickWheel,dt)
            if not ok then closeWheel(); log("RADIO: roue indisponible "..tostring(cmd))
            else action=cmd end
        end
        context.wait=0.4
    elseif action then closeContext("menu externe") else action=contextTick(dt,nearCamp or spot~=nil) end
    if action=="radio:wheel" then
        local ok,opened=pcall(openWheel,spot,1)
        if not ok or not opened then
            closeWheel(); context.stage="radio"; log("RADIO: roue VISE indisponible, commandes GameUI.")
        end
        action=nil
    end
    if action and action:match("^radio:") and not rest then
        local r=camp and camp.radio
        if r and exists(r.handle) and (nearCamp or spot==r) then
            local ok,err=pcall(radioControl,r,action:sub(7))
            if not ok then
                log("RADIO: "..tostring(err)); pcall(radioOff,r); radioNote(r,"Erreur audio")
            end
            if spot==r then context.stage=action=="radio:volume" and "volume" or "radio" end
        else log("RADIO: approchez du poste ou verifiez les API.") end
    end

    if action and (action:match("^cook:[12]$") or action:match("^eat:[12]$")) then
        startMeal(action:match("^(%a+):"),tonumber(action:sub(-1)))

    end
    if action=="remember" then local ok,err=pcall(rememberLook); if not ok then log("LOOK: "..tostring(err)) end
    elseif action=="diagnostic" then diagnostics()
    elseif action=="bed:phone" then changeBedPose(PHONE)
    elseif action=="bed:rest" then changeBedPose(LOUNGE)
    elseif action and action:match("^nap:%d+$") and sleepHours[tonumber(action:sub(5))] then
        sleepLying(tonumber(action:sub(5)))
    elseif action=="cancel_rest" then local food=rest and rest.recipe;stopRest(); log(food and "INFO: Preparation annulee." or "Repos annule via GameUI.")
    elseif action=="reset" then B=readBindings(nil); commitBindings() end
    if action=="remove" then requestCleanup("retrait")
    elseif action=="create" and not camp then begin()
    elseif action=="dismiss" and guest then guest.dismiss=true
    elseif action and action:match("^pause:") then pauseAtCamp(action:sub(7))
    elseif action=="invite:lucia" then invite("lucia")
    elseif action=="invite:jason" then invite("jason")
    elseif action and not rest then
        local simple=action:match("^simple:(%d+)$")
        local hours=tonumber(simple or action:match("^sleep:(%d+)$"))
        if hours and sleepHours[hours] then beginRest(hours,simple~=nil) end
    end
    local c = camp
    if not c then return end
    if c.phase == "cleanup" then clean(c); return end
    c.elapsed = c.elapsed + math.min(math.max(dt,0),1)
    local h = player()
    if not h or h ~= c.owner then requestCleanup("joueur change"); return end
    local px,py,pz = vise.native.call("ENTITY::GET_ENTITY_COORDS", "h,b->v3", h,true)
    if absDistance(px,py,pz,c.x,c.y,c.z) > CFG.cleanupDistance
        or vise.native.call("PED::IS_PED_DEAD_OR_DYING", "h,b->b", h,true) then
        requestCleanup("distance ou joueur mort"); return
    end
    if c.phase == "ground" then
        local gz = ground(c.x,c.y,c.z)
        local lz = ground(c.lx,c.ly,c.lz)
        if gz and lz and math.abs(gz-lz) < 0.65 then
            for i=#c.props,1,-1 do
                local prop=c.props[i]
                local tz=ground(prop.x,prop.y,prop.z)
                if not tz or math.abs(tz-gz)>0.65 then
                    if c.elapsed<CFG.groundTimeout then return end
                    table.remove(c.props,i)
                    log("INFO: sol inadapte "..prop.key)
                else prop.floor=tz end
            end
            for _,prop in ipairs(c.props) do
                if prop.key~="blanket" or c.bed then table.insert(c.models,prop.model) end
                if prop.key=="bed" then c.bed=prop end
                if prop.key=="lamp" then c.lamp=prop end
            end
            c.z,c.lz = gz,lz
            c.assetRequested = true
            vise.native.call("STREAMING::REQUEST_NAMED_PTFX_ASSET", "u32->", c.asset)
            c.phase,c.elapsed = "asset",0
        elseif c.elapsed > CFG.groundTimeout then requestCleanup("sol non trouve ou pente") end
    elseif c.phase == "asset" then
        if vise.native.call("STREAMING::HAS_NAMED_PTFX_ASSET_LOADED", "u32->b", c.asset) then
            c.phase,c.elapsed = "spawn",0
        elseif c.elapsed > CFG.assetTimeout then requestCleanup("dictionnaire PTFX non charge") end
    elseif c.phase == "spawn" then
        if not c.req then
            local x,y,z = c.x,c.y,c.z
            if c.index == 2 then x,y,z = c.lx,c.ly,c.lz end
            if c.index>=3 then local prop=c.props[c.index-2]; x,y,z=prop.x,prop.y,prop.floor end
            local req = vise.native.call("VISE::_CREATE_OBJECT_TRACKED", "u64,v3,b->u32",
                c.models[c.index], x,y,z+0.15,false)
            if not req or req == 0 then
                if not skipOptionalProp(c) then requestCleanup("creation refusee") end
                return
            end
            c.req,c.elapsed = req,0
        else
            local done, success = poll(c)
            if not done then
                if c.elapsed > CFG.spawnTimeout then requestCleanup("creation trop lente") end
                return
            end
            if not success then
                if not skipOptionalProp(c) then requestCleanup("creation echouee") end
                return
            end
            local ent = c.entities[#c.entities]
            if not exists(ent) then requestCleanup("objet disparu"); return end
            vise.native.call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY", "h,b,b->", ent,true,true)
            if not vise.native.call("ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY", "h,b->b", ent,false)
                or vise.native.call("ENTITY::IS_ENTITY_IN_WATER", "h->b", ent) then
                if skipOptionalProp(c) then
                    deleteOwned(ent)
                    if not exists(ent) then table.remove(c.entities); return end
                end
                requestCleanup("placement refuse ou dans l'eau"); return
            end
            local p=c.props[c.index-2]
            if p and (p.key=="bed" or p.key=="blanket") and vise.native.resolve("ENTITY::SET_ENTITY_COORDS_NO_OFFSET") then
                local x,y,z=vise.native.call("ENTITY::GET_ENTITY_COORDS","h,b->v3",ent,true)
                local lift=CFG.matLift+(B.highMat and 0.12 or 0)
                if p.key=="blanket" then
                    p.drop=CFG.pillowDrop+(B.lowPillow and 0.04 or 0)
                    lift=c.bed.floor-p.floor-p.drop
                    p.base=z-p.floor
                    p.handle=ent;c.pillow=p
                    if vise.native.resolve("ENTITY::SET_ENTITY_COLLISION") then
                        vise.native.call("ENTITY::SET_ENTITY_COLLISION","h,b,b,b->",ent,false,true,false)
                    end
                end
                local moved=pcall(vise.native.call,"ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",
                    ent,x,y,z+lift,false,false,false,0.0)
                if moved then p.floor=p.floor+lift end
                log("BED: "..p.key.." lift="..lift.." ok="..tostring(moved))
            end
            if p and p.key=="radio" then
                p.handle=ent; p.radius=1.15; c.radio=p
                pcall(radioOff,p)
            end
            if p and (p.key=="chair" or p.key=="bed") then
                p.radius=p.key=="chair" and 1.5 or 1.35
                p.handle=ent
                p.yaw=p.key=="chair" and facing(c.x-p.x,c.y-p.y) or c.yaw
                local angle=(p.yaw+(p.key=="chair" and (CFG.chairYaw+(B.flip and math.pi or 0)) or math.pi/2))%(2*math.pi)
                if vise.native.resolve("ENTITY::SET_ENTITY_HEADING") then
                    vise.native.call("ENTITY::SET_ENTITY_HEADING","h,f32->",ent,angle)
                end
                if vise.native.resolve("ENTITY::SET_ENTITY_COLLISION") then
                    vise.native.call("ENTITY::SET_ENTITY_COLLISION","h,b,b,b->",ent,true,true,false)
                end
            end
            vise.native.call("ENTITY::FREEZE_ENTITY_POSITION", "h,b->", ent,true)
            c.index = c.index + 1
            if c.index > #c.models then c.phase,c.elapsed = "ignite",0 end
        end
    elseif c.phase == "ignite" then
        vise.native.call("GRAPHICS::USE_PARTICLE_FX_ASSET", "i32->", signed32(c.asset))
        local fx = vise.native.call("GRAPHICS::_START_PTFX_LOOPED_AT_COORD",
            "i32,v3,v3,f32,b,b,b,b,i32->i32", signed32(vise.joaat(CFG.effect)),
            c.x,c.y,c.z+CFG.effectHeight,0,0,0,CFG.effectScale,false,false,false,false,0)
        if not fx or fx == 0 or fx == -1 then requestCleanup("PTFX refuse"); return end
        c.fx=fx

        c.phase,c.elapsed="active",0
        log("Feu allume. "..B.removeKey.." pour eteindre.")
    elseif c.phase == "active" then
        for _, ent in ipairs(c.entities) do
            if not exists(ent) then requestCleanup("objet disparu"); return end
        end
        if not vise.native.call("GRAPHICS::DOES_PARTICLE_FX_LOOPED_EXIST", "i32->b", c.fx) then
            requestCleanup("effet disparu"); return
        end
        local flicker = 0.9 + 0.08*math.sin(c.elapsed*13) + 0.04*math.sin(c.elapsed*29)
        vise.native.call("GRAPHICS::DRAW_LIGHT_WITH_RANGE", "v3,i32,i32,i32,f32,f32->",
            c.x,c.y,c.z+CFG.effectHeight,255,124,49,CFG.lightRange,CFG.lightIntensity*flicker)
        if c.lamp then
            vise.native.call("GRAPHICS::DRAW_LIGHT_WITH_RANGE","v3,i32,i32,i32,f32,f32->",
                c.lamp.x,c.lamp.y,c.lamp.floor+0.35,255,214,155,4,1.3)
        end
        local okRadio,err=pcall(radioCheck,c.radio,dt)
        if not okRadio and c.radio then
            c.radio.check=nil
            log("RADIO: verification impossible "..tostring(err))
        end
        restTick(dt)
        fitPillow(rest,dt)
        cameraTick(rest,dt)
        if guest then guestTick(dt) end
    end
end
local restoreCamp=false
if vise.events and type(vise.events.on)=="function" then
    pcall(vise.events.on,"vise.mods.restore_all",function() restoreCamp=true end)
end
vise.on_tick(function(dt)
    if restoreCamp then
        restoreCamp=false
        pcall(requestCleanup,"restauration VISE")
    end
    local ok, err = pcall(step, dt)
    if not ok then
        if not warned then log("Erreur native : " .. tostring(err)); warned = true end
        requestCleanup("erreur native")
    else
        warned = false
    end
end)
vise.on_unload(function(reason)
    cameraStop(rest)
    closeWheel()
    if reason~="shutdown" then
        pcall(closeContext,"unload")
        for _,c in pairs(remembered) do releaseLook(c) end
        if guest then clearLook(guest) end
    end
    if context.id then log("GAMEUI: fermeture non confirmee au dechargement.") end
    if not camp then return end
    if reason == "shutdown" or not vise.native.available() then
        log("Arret hote : nettoyage natif non garanti. Utiliser "..B.removeKey.." avant de quitter.")
        return
    end
    stopRest()
    local c = camp
    local ok, err = pcall(clean,c)
    if guest and guest.req then
        pcall(function() vise.native.call("VISE::_CREATE_RELEASE","u32->",guest.req) end)
        log("Invitation encore en attente au rechargement : un invite peut subsister.")
    end
    if c.req then
        -- No more ticks after unload; pending requests have no cancellation primitive.
        pcall(function() vise.native.call("VISE::_CREATE_RELEASE", "u32->", c.req) end)
        log("Creation encore en attente au rechargement : un objet peut subsister.")
    end
    if not ok then log("Nettoyage incomplet : " .. tostring(err)) end
end)
log("v0.20.0 charge | menu "..B.menuKey.." | "..B.createKey.." installer | "..B.removeKey.." retirer | solo")
if not menuSupported then log("HUD independant indisponible ; GameUI natif reste possible.") end
