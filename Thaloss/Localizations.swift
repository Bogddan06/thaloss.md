import Foundation

enum AppTranslations {
  struct Entry {
    let ru: String
    let de: String
  }

  static func text(romanian: String, english: String, language: String) -> String {
    switch language {
    case "en": return english
    case "ru": return entries[english]?.ru ?? english
    case "de": return entries[english]?.de ?? english
    default: return romanian
    }
  }

  static let entries: [String: Entry] = [
    "3 days": .init(ru: "3 дня", de: "3 Tage"),
    "7 days": .init(ru: "7 дней", de: "7 Tage"),
    "A clear view of your fleet and bioreactor.": .init(
      ru: "Всё о вашем флоте и биореакторе.", de: "Ihre Flotte und Ihr Bioreaktor im Überblick."),
    "A connected ecosystem": .init(ru: "Связанная экосистема", de: "Ein vernetztes Ökosystem"),
    "A living ecosystem.": .init(ru: "Живая экосистема.", de: "Ein lebendiges Ökosystem."),
    "About thaloss.md": .init(ru: "О thaloss.md", de: "Über thaloss.md"),
    "About the app": .init(ru: "О приложении", de: "Über die App"),
    "Active": .init(ru: "Активен", de: "Aktiv"),
    "Activity": .init(ru: "Активность", de: "Aktivität"),
    "All": .init(ru: "Все", de: "Alle"),
    "An iOS app for monitoring bioremediation catamaran fleets and bioreactor cultures.": .init(
      ru: "Приложение iOS для мониторинга катамаранов биоремедиации и культур в биореакторе.",
      de:
        "Eine iOS-App zur Überwachung von Katamaranen zur Bioremediation und Kulturen im Bioreaktor."
    ),
    "App language": .init(ru: "Язык приложения", de: "App-Sprache"),
    "Automatic": .init(ru: "Автоматический", de: "Automatisch"),
    "Automatic updates": .init(ru: "Автообновление", de: "Automatische Aktualisierung"),
    "Battery": .init(ru: "Батарея", de: "Akku"),
    "Battery level": .init(ru: "Заряд батареи", de: "Akkustand"),
    "Biomass": .init(ru: "Биомасса", de: "Biomasse"),
    "Biomass, oxygen and culture parameters.": .init(
      ru: "Биомасса, кислород и параметры культуры.",
      de: "Biomasse, Sauerstoff und Kulturparameter."),
    "Bioreactor parameters": .init(ru: "Параметры биореактора", de: "Bioreaktorparameter"),
    "Bioremediation and monitoring cycle.": .init(
      ru: "Цикл биоремедиации и мониторинга.", de: "Bioremediations- und Überwachungszyklus."),
    "CULTURE DAY": .init(ru: "ДЕНЬ КУЛЬТУРЫ", de: "KULTURTAG"),
    "Cancel": .init(ru: "Отмена", de: "Abbrechen"),
    "Care for the water that feeds us.": .init(
      ru: "Забота о воде, которая нас кормит.", de: "Für das Wasser, das uns ernährt."),
    "Care for water.\nIn real time.": .init(
      ru: "Забота о воде.\nВ реальном времени.", de: "Für das Wasser.\nIn Echtzeit."),
    "Center on vessel": .init(ru: "Показать устройство", de: "Gerät zentrieren"),
    "Chart for the last %d days": .init(
      ru: "График за последние %d дней", de: "Diagramm der letzten %d Tage"),
    "Circulation": .init(ru: "Циркуляция", de: "Umwälzung"),
    "Clear search": .init(ru: "Очистить поиск", de: "Suche löschen"),
    "Configured": .init(ru: "Настроено", de: "Konfiguriert"),
    "Connection": .init(ru: "Соединение", de: "Verbindung"),
    "Connections": .init(ru: "Подключения", de: "Verbindungen"),
    "Culture growth": .init(ru: "Рост культуры", de: "Kulturwachstum"),
    "Culture temperature": .init(ru: "Температура культуры", de: "Kulturtemperatur"),
    "Current location": .init(ru: "Текущее положение", de: "Aktueller Standort"),
    "Current map: Apple Maps. Google Maps can be configured in the project.": .init(
      ru: "Текущая карта: Apple Maps. Google Maps можно настроить в проекте.",
      de: "Aktuelle Karte: Apple Maps. Google Maps lässt sich im Projekt konfigurieren."),
    "Current speed": .init(ru: "Текущая скорость", de: "Aktuelle Geschwindigkeit"),
    "Device": .init(ru: "Устройство", de: "Gerät"),
    "Device name": .init(ru: "Имя устройства", de: "Gerätename"),
    "Device operating state.": .init(
      ru: "Рабочее состояние устройства.", de: "Betriebszustand des Geräts."),
    "Device state": .init(ru: "Состояние устройства", de: "Gerätezustand"),
    "Device status": .init(ru: "Статус устройства", de: "Gerätestatus"),
    "Device telemetry channel.": .init(
      ru: "Канал телеметрии устройства.", de: "Telemetriekanal des Geräts."),
    "Dissolved oxygen": .init(ru: "Растворённый кислород", de: "Gelöster Sauerstoff"),
    "Done": .init(ru: "Готово", de: "Fertig"),
    "Every vessel. One clear view.": .init(
      ru: "Все устройства на одном экране.", de: "Alle Geräte. Ein klarer Überblick."),
    "Everything in balance.": .init(ru: "Всё в равновесии.", de: "Alles im Gleichgewicht."),
    "Export CSV report": .init(ru: "Экспорт отчёта CSV", de: "CSV-Bericht exportieren"),
    "Export failed": .init(ru: "Ошибка экспорта", de: "Export fehlgeschlagen"),
    "Fleet": .init(ru: "Флот", de: "Flotte"),
    "Fleet activity log.": .init(
      ru: "Журнал активности флота.", de: "Aktivitätsprotokoll der Flotte."),
    "GPS · propulsion · sensors · bioreactor: all systems operational.": .init(
      ru: "GPS · двигатели · датчики · биореактор: все системы исправны.",
      de: "GPS · Antrieb · Sensoren · Bioreaktor: alle Systeme betriebsbereit."),
    "Ghidighici Lake": .init(ru: "Озеро Гидигич", de: "Ghidighici-See"),
    "Google Maps is ready for an API key.": .init(
      ru: "Для Google Maps необходим ключ API.", de: "Google Maps benötigt einen API-Schlüssel."),
    "Home": .init(ru: "Главная", de: "Start"),
    "Intelligent monitoring": .init(ru: "Умный мониторинг", de: "Intelligente Überwachung"),
    "Key required": .init(ru: "Нужен ключ", de: "Schlüssel fehlt"),
    "Language": .init(ru: "Язык", de: "Sprache"),
    "Last activity": .init(ru: "Последняя активность", de: "Letzte Aktivität"),
    "Light": .init(ru: "Освещение", de: "Licht"),
    "Local": .init(ru: "Локально", de: "Lokal"),
    "Local data reset": .init(ru: "Локальные данные сброшены", de: "Lokale Daten zurückgesetzt"),
    "Manual": .init(ru: "Ручной", de: "Manuell"),
    "Map": .init(ru: "Карта", de: "Karte"),
    "Map layers": .init(ru: "Слои карты", de: "Kartenebenen"),
    "Metric": .init(ru: "Показатель", de: "Messwert"),
    "Microalgae consortium": .init(ru: "Консорциум микроводорослей", de: "Mikroalgenkultur"),
    "Name": .init(ru: "Имя", de: "Name"),
    "No recent device data.": .init(
      ru: "Нет актуальных данных устройства.", de: "Keine aktuellen Gerätedaten."),
    "No vessels match this filter.": .init(
      ru: "Нет устройств с таким фильтром.", de: "Keine Geräte für diesen Filter."),
    "Offline": .init(ru: "Нет связи", de: "Offline"),
    "On the same map.": .init(ru: "На одной карте.", de: "Alles auf einer Karte."),
    "Online": .init(ru: "На связи", de: "Online"),
    "Online average": .init(ru: "Средний заряд", de: "Online-Durchschnitt"),
    "Operating mode": .init(ru: "Режим работы", de: "Betriebsmodus"),
    "Operating mode changed: automatic": .init(
      ru: "Режим работы: автоматический", de: "Betriebsmodus: automatisch"),
    "Operating mode changed: manual": .init(
      ru: "Режим работы: ручной", de: "Betriebsmodus: manuell"),
    "Operating mode changed: standby": .init(
      ru: "Режим работы: ожидание", de: "Betriebsmodus: Bereitschaft"),
    "Operational": .init(ru: "Исправно", de: "Betriebsbereit"),
    "Oxygen": .init(ru: "Кислород", de: "Sauerstoff"),
    "Pause": .init(ru: "Пауза", de: "Pausieren"),
    "Paused": .init(ru: "На стоянке", de: "Pausiert"),
    "Period": .init(ru: "Период", de: "Zeitraum"),
    "Photosynthetic photon flux: µmol/m²/s.": .init(
      ru: "Фотосинтетический поток фотонов: мкмоль/м²/с.",
      de: "Photosynthetischer Photonenfluss: µmol/m²/s."),
    "Preferences": .init(ru: "Предпочтения", de: "Präferenzen"),
    "Recirculation pump flow rate.": .init(
      ru: "Расход рециркуляционного насоса.", de: "Durchfluss der Umwälzpumpe."),
    "Reports": .init(ru: "Отчёты", de: "Berichte"),
    "Reset": .init(ru: "Сбросить", de: "Zurücksetzen"),
    "Reset data": .init(ru: "Сбросить данные", de: "Daten zurücksetzen"),
    "Reset local data?": .init(ru: "Сбросить локальные данные?", de: "Lokale Daten zurücksetzen?"),
    "Resume": .init(ru: "Продолжить", de: "Fortsetzen"),
    "SELECTED VESSEL": .init(ru: "ВЫБРАННОЕ УСТРОЙСТВО", de: "AUSGEWÄHLTES GERÄT"),
    "Satellite": .init(ru: "Спутник", de: "Satellit"),
    "Save": .init(ru: "Сохранить", de: "Speichern"),
    "Science in every drop": .init(ru: "Наука в каждой капле", de: "Wissenschaft in jedem Tropfen"),
    "Search name or ID…": .init(ru: "Поиск по имени или ID…", de: "Name oder ID suchen…"),
    "Search vessel or Ghidighici…": .init(
      ru: "Устройство или Гидигич…", de: "Gerät oder Ghidighici suchen…"),
    "Settings": .init(ru: "Настройки", de: "Einstellungen"),
    "Solar power + battery.": .init(ru: "Солнечная энергия и батарея.", de: "Solarenergie + Akku."),
    "Speed": .init(ru: "Скорость", de: "Geschwindigkeit"),
    "Standard map": .init(ru: "Обычная карта", de: "Standardkarte"),
    "Standby": .init(ru: "Ожидание", de: "Bereitschaft"),
    "System health": .init(ru: "Состояние систем", de: "Systemstatus"),
    "Telemetry": .init(ru: "Телеметрия", de: "Telemetrie"),
    "Temperature sensor reading.": .init(
      ru: "Показания датчика температуры.", de: "Messwert des Temperatursensors."),
    "Thresholds depend on the cultured species.": .init(
      ru: "Пороговые значения зависят от вида культуры.",
      de: "Grenzwerte hängen von der kultivierten Art ab."),
    "Travel speed of the active vessel.": .init(
      ru: "Скорость движения активного устройства.", de: "Fahrgeschwindigkeit des aktiven Geräts."),
    "Unavailable": .init(ru: "Недоступно", de: "Nicht verfügbar"),
    "Up to 32 characters.": .init(ru: "Не более 32 символов.", de: "Bis zu 32 Zeichen."),
    "Updates every 3 seconds": .init(
      ru: "Обновление каждые 3 секунды", de: "Aktualisierung alle 3 Sekunden"),
    "Usage status": .init(ru: "Статус использования", de: "Nutzungsstatus"),
    "Vessels": .init(ru: "Устройства", de: "Geräte"),
    "View activity log": .init(ru: "Открыть журнал активности", de: "Aktivitätsprotokoll öffnen"),
    "View on map": .init(ru: "На карте", de: "Auf der Karte"),
    "Working": .init(ru: "В работе", de: "Im Einsatz"),
    "Your Thaloss experience": .init(ru: "Ваш Thaloss", de: "Ihr Thaloss-Erlebnis"),
    "Your bioreactor culture, over time.": .init(
      ru: "Развитие культуры в биореакторе.", de: "Ihre Bioreaktorkultur im Zeitverlauf."),
    "Your fleet.": .init(ru: "Ваш флот.", de: "Ihre Flotte."),
    "Zoom in": .init(ru: "Увеличить", de: "Vergrößern"),
    "Zoom out": .init(ru: "Уменьшить", de: "Verkleinern"),
    "vessels on map": .init(ru: "устройств на карте", de: "Geräte auf der Karte"),
    "Bioreactor monitoring started": .init(
      ru: "Мониторинг биореактора запущен", de: "Bioreaktorüberwachung gestartet"),
    "Vessel paused": .init(ru: "Устройство на стоянке", de: "Gerät pausiert"),
  ]
}
