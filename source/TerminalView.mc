import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Position;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.UserProfile;
import Toybox.WatchUi;
import Toybox.Weather;

class TerminalView extends WatchUi.WatchFace {
    const BLACK = 0x000000;
    const DARK_FOREGROUND = 0xEEEEEE;
    const DARK_MUTED = 0x9A9A9A;
    const DARK_ACCENT = 0x78B878;
    const DEFAULT_HEADER_NAME = "fenix";

    var monoTextFont;

    // Keep these IDs in sync with the lists in settings.xml.
    enum {
        ROW_OFF = 0, ROW_HEART_RATE = 1, ROW_BODY_BATTERY = 2, ROW_STEPS = 3,
        ROW_BATTERY = 4, ROW_STRESS = 5, ROW_CALORIES = 6, ROW_DISTANCE = 7,
        ROW_FLOORS = 8, ROW_BATTERY_DAYS = 9, ROW_WEATHER = 10, ROW_SUN = 11,
        ROW_VO2_RUN = 12, ROW_VO2_BIKE = 13
    }

    function initialize() {
        WatchFace.initialize();
    }

    function onUpdate(dc) {
        var width = dc.getWidth();
        var height = dc.getHeight();
        var colors = themeColors();
        var useMonospace = Application.Properties.getValue("fontStyle") == 1;
        if (useMonospace && monoTextFont == null) {
            monoTextFont = WatchUi.loadResource($.Rez.Fonts.TerminalMonoText) as Graphics.FontType;
        }
        var textFont = useMonospace ? monoTextFont : Graphics.FONT_XTINY;
        var statusFont = useMonospace ? monoTextFont : Graphics.FONT_TINY;
        dc.setColor(colors[1], colors[0]);
        dc.clear();

        drawHeader(dc, width, statusFont, colors);
        drawClock(dc, width, colors);

        var date = Gregorian.info(Time.now(), Time.FORMAT_LONG);
        var dateText = date.day_of_week + " " + date.day.format("%02d") + " " + date.month;
        drawLeftText(dc, 30, 83, textFont, dateText, colors[2]);

        var info = ActivityMonitor.getInfo();
        var stats = System.getSystemStats();
        var rows = [
            getRow(configuredRow("row1", ROW_HEART_RATE), info, stats),
            getRow(configuredRow("row2", ROW_BODY_BATTERY), info, stats),
            getRow(configuredRow("row3", ROW_STEPS), info, stats),
            getRow(configuredRow("row4", ROW_VO2_BIKE), info, stats),
            getRow(configuredRow("row5", ROW_WEATHER), info, stats),
            getRow(configuredRow("row6", ROW_SUN), info, stats)
        ];

        var y = 101;
        for (var i = 0; i < rows.size(); i++) {
            if (rows[i] != null) { drawRow(dc, rows[i], y, textFont, colors); }
            y += 15;
        }

        drawFooter(dc, width, height, stats, statusFont, colors);
    }

    function themeColors() {
        var theme = Application.Properties.getValue("theme");
        if (theme == 1) {
            // Solarized Light: warm paper background, slate text, muted labels, olive accent.
            return [0xFDF6E3, 0x586E75, 0x93A1A1, 0x859900];
        }
        return [BLACK, DARK_FOREGROUND, DARK_MUTED, DARK_ACCENT];
    }

    function drawLeftText(dc, x, y, font, text, foreground) {
        dc.setColor(foreground, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, text, Graphics.TEXT_JUSTIFY_LEFT);
    }

    function configuredRow(key, defaultValue) {
        var value = Application.Properties.getValue(key);
        if (value instanceof Lang.Number && value >= ROW_OFF && value <= ROW_VO2_BIKE) {
            return value;
        }
        return defaultValue;
    }

    function drawHeader(dc, width, font, colors) {
        var prefix = "garmin$";
        var name = Application.Properties.getValue("headerName");
        if (!(name instanceof Lang.String) || name.length() == 0) {
            name = DEFAULT_HEADER_NAME;
        }
        var prefixWidth = dc.getTextWidthInPixels(prefix, font);
        var gap = dc.getTextWidthInPixels(" ", font);
        // Leave room for the circular edge above the clock.
        var maxNameWidth = width * 57 / 100 - prefixWidth - gap;
        if (dc.getTextWidthInPixels(name, font) > maxNameWidth) {
            var end = name.length();
            do {
                end -= 1;
            } while (end > 0 && dc.getTextWidthInPixels(name.substring(0, end) + ".", font) > maxNameWidth);
            name = end > 0 ? name.substring(0, end) + "." : ".";
        }
        var total = prefixWidth + gap + dc.getTextWidthInPixels(name, font);
        var x = (width - total) / 2;
        drawLeftText(dc, x, 12, font, prefix, colors[3]);
        drawLeftText(dc, x + prefixWidth + gap, 12, font, name, colors[1]);
    }

    function drawClock(dc, width, colors) {
        var clock = System.getClockTime();
        var font = Graphics.FONT_NUMBER_MEDIUM;
        var secondsFont = Graphics.FONT_TINY;
        var hours = clock.hour.format("%02d");
        var minutes = clock.min.format("%02d");
        var seconds = clock.sec.format("%02d");
        var baseline = 78;
        var colonWidth = 16;
        var secondsColonWidth = 9;
        var gap = 5;
        var hourWidth = dc.getTextWidthInPixels(hours, font);
        var minuteWidth = dc.getTextWidthInPixels(minutes, font);
        var secondsWidth = dc.getTextWidthInPixels(seconds, secondsFont);
        var total = hourWidth + colonWidth + minuteWidth + gap + secondsColonWidth + secondsWidth;
        var hourX = (width - total) / 2;
        var minuteX = hourX + hourWidth + colonWidth;
        var secondsColonX = minuteX + minuteWidth + gap;
        var timeY = baseline - Graphics.getFontAscent(font);

        drawLeftText(dc, hourX, timeY, font, hours, colors[1]);
        drawClockColon(dc, hourX + hourWidth + colonWidth / 2, baseline - 22, baseline - 7, 4, colors[1]);
        drawLeftText(dc, minuteX, timeY, font, minutes, colors[1]);
        drawClockColon(dc, secondsColonX + secondsColonWidth / 2, baseline - 10, baseline - 3, 2, colors[2]);
        drawLeftText(dc, secondsColonX + secondsColonWidth, baseline - Graphics.getFontAscent(secondsFont), secondsFont, seconds, colors[2]);
    }

    function drawClockColon(dc, x, top, bottom, radius, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(x, top, radius);
        dc.fillCircle(x, bottom, radius);
    }

    function drawRow(dc, row, y, font, colors) {
        var label = row[0];
        var value = row[1];
        var progress = row[2];
        var valueX = 87;
        drawLeftText(dc, 30, y, font, label, colors[2]);
        if (row.size() == 4) {
            drawSunTimes(dc, valueX, y, font, value, row[3], colors);
            return;
        }
        drawLeftText(dc, valueX, y, font, value, colors[1]);
        if (progress != null) {
            var barX = valueX + dc.getTextWidthInPixels(value, font) + 5;
            drawLeftText(dc, barX, y, font, "[" + progressBar(progress, 6) + "]", colors[3]);
        }
    }

    function drawSunTimes(dc, x, y, font, sunrise, sunset, colors) {
        var arrowY = y + Graphics.getFontAscent(font) - 9;
        drawSunArrow(dc, x, arrowY, true, colors[3]);
        drawLeftText(dc, x + 9, y, font, sunrise, colors[1]);

        var sunsetX = x + 15 + dc.getTextWidthInPixels(sunrise, font);
        drawSunArrow(dc, sunsetX, arrowY, false, colors[3]);
        drawLeftText(dc, sunsetX + 9, y, font, sunset, colors[1]);
    }

    function drawSunArrow(dc, x, y, up, color) {
        var tip = up ? y : y + 8;
        var wings = up ? y + 3 : y + 5;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(x + 3, y, x + 3, y + 8);
        dc.drawLine(x, wings, x + 3, tip);
        dc.drawLine(x + 3, tip, x + 6, wings);
    }

    function wholeNumber(value) {
        return value == null ? "--" : Math.round(value).toNumber().toString();
    }

    function getRow(index, info, stats) {
        if (index == ROW_HEART_RATE) {
            var hr = latestHeartRate();
            return ["hr", wholeNumber(hr) + " bpm", null];
        }
        if (index == ROW_BODY_BATTERY) {
            var body = latestBodyBattery();
            return ["body", wholeNumber(body), body];
        }
        if (index == ROW_STEPS) {
            var steps = info.steps == null ? 0 : info.steps;
            var goal = info.stepGoal == null || info.stepGoal == 0 ? 10000 : info.stepGoal;
            return ["steps", wholeNumber(steps), percent(steps, goal)];
        }
        if (index == ROW_BATTERY) {
            var battery = stats.battery;
            return ["batt", wholeNumber(battery) + "%", battery];
        }
        if (index == ROW_STRESS) {
            var stress = info.stressScore;
            return ["stress", wholeNumber(stress), stress];
        }
        if (index == ROW_CALORIES) {
            return ["cal", wholeNumber(info.calories) + " kcal", null];
        }
        if (index == ROW_DISTANCE) {
            var km = info.distance == null ? 0.0 : info.distance / 100000.0;
            return ["dist", km.format("%.1f") + " km", null];
        }
        if (index == ROW_FLOORS) {
            var floors = info.floorsClimbed == null ? 0 : info.floorsClimbed;
            var floorGoal = info.floorsClimbedGoal == null || info.floorsClimbedGoal == 0 ? 10 : info.floorsClimbedGoal;
            return ["floors", wholeNumber(floors), percent(floors, floorGoal)];
        }
        if (index == ROW_BATTERY_DAYS) {
            return ["batt", wholeNumber(stats.batteryInDays) + " d", null];
        }
        if (index == ROW_WEATHER) { return weatherRow(); }
        if (index == ROW_SUN) { return sunRow(); }
        if (index == ROW_VO2_RUN) {
            var runningVo2 = UserProfile.getProfile().vo2maxRunning;
            return ["vo2max", wholeNumber(runningVo2) + " ml/kg/min", null];
        }
        if (index == ROW_VO2_BIKE) {
            var cyclingVo2 = UserProfile.getProfile().vo2maxCycling;
            return ["vo2max", wholeNumber(cyclingVo2) + " ml/kg/min", null];
        }
        return null;
    }

    function latestHeartRate() {
        try {
            var it = ActivityMonitor.getHeartRateHistory(5, true);
            var sample = it.next();
            if (sample != null && sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) { return sample.heartRate; }
        } catch (e) { }
        return null;
    }

    function latestBodyBattery() {
        try {
            var it = SensorHistory.getBodyBatteryHistory({:period => 1});
            var sample = it.next();
            if (sample != null) { return sample.data; }
        } catch (e) { }
        return null;
    }

    function weatherRow() {
        try {
            var conditions = Weather.getCurrentConditions();
            if (conditions != null && conditions.temperature != null) {
                return ["wx", wholeNumber(conditions.temperature) + "° " + conditionName(conditions.condition), null];
            }
        } catch (e) { }
        return ["wx", "--° --", null];
    }

    function conditionName(condition) {
        if (condition == null) { return "--"; }
        if (condition == Weather.CONDITION_CLEAR || condition == Weather.CONDITION_MOSTLY_CLEAR) { return "sunny"; }
        if (condition == Weather.CONDITION_PARTLY_CLOUDY || condition == Weather.CONDITION_PARTLY_CLEAR) { return "partly"; }
        if (condition == Weather.CONDITION_CLOUDY || condition == Weather.CONDITION_MOSTLY_CLOUDY) { return "cloudy"; }
        if (condition == Weather.CONDITION_RAIN || condition == Weather.CONDITION_LIGHT_RAIN || condition == Weather.CONDITION_HEAVY_RAIN) { return "rain"; }
        if (condition == Weather.CONDITION_SNOW || condition == Weather.CONDITION_LIGHT_SNOW || condition == Weather.CONDITION_HEAVY_SNOW) { return "snow"; }
        if (condition == Weather.CONDITION_WINDY) { return "windy"; }
        if (condition == Weather.CONDITION_THUNDERSTORMS || condition == Weather.CONDITION_SCATTERED_THUNDERSTORMS) { return "storm"; }
        if (condition == Weather.CONDITION_FOG || condition == Weather.CONDITION_HAZY) { return "fog"; }
        if (condition == Weather.CONDITION_SCATTERED_SHOWERS || condition == Weather.CONDITION_LIGHT_SHOWERS) { return "showers"; }
        return "cloudy";
    }

    function sunRow() {
        try {
            var positionInfo = Position.getInfo();
            if (positionInfo == null || positionInfo.position == null) { return ["sun", "--:--", null, "--:--"]; }
            var now = Time.now();
            var sunrise = Weather.getSunrise(positionInfo.position, now);
            var sunset = Weather.getSunset(positionInfo.position, now);
            var riseText = sunrise == null ? "--:--" : clockText(sunrise);
            var setText = sunset == null ? "--:--" : clockText(sunset);
            return ["sun", riseText, null, setText];
        } catch (e) { }
        return ["sun", "--:--", null, "--:--"];
    }

    function clockText(moment) {
        var parts = Gregorian.info(moment, Time.FORMAT_SHORT);
        return parts.hour.format("%02d") + ":" + parts.min.format("%02d");
    }

    function drawFooter(dc, width, height, stats, font, colors) {
        var prompt = "$";
        var connection = System.getDeviceSettings().phoneConnected ? "bt" : "-";
        var messageText = wholeNumber(notificationCount()) + "msg";
        var statusText = connection + " " + messageText;
        var promptWidth = dc.getTextWidthInPixels(prompt, font);
        var statusWidth = dc.getTextWidthInPixels(statusText, font);
        var batteryText = wholeNumber(stats.battery) + "%";
        var batteryWidth = dc.getTextWidthInPixels(batteryText, font);
        var gap = 8;
        var total = promptWidth + gap + statusWidth + gap + batteryWidth;
        var x = (width - total) / 2;
        var y = height - 43;

        drawLeftText(dc, x, y, font, prompt, colors[3]);
        x += promptWidth + gap;
        drawLeftText(dc, x, y, font, statusText, colors[1]);
        x += statusWidth + gap;
        drawLeftText(dc, x, y, font, batteryText, colors[1]);
    }

    function notificationCount() {
        try {
            var iterator = Complications.getComplications();
            var complication = iterator.next();
            while (complication != null) {
                if (complication.getType() == Complications.COMPLICATION_TYPE_NOTIFICATION_COUNT && complication.value != null) {
                    return complication.value;
                }
                complication = iterator.next();
            }
        } catch (e) { }
        return 0;
    }

    function percent(value, goal) {
        if (goal <= 0) { return 0; }
        var p = value * 100 / goal;
        return p > 100 ? 100 : p;
    }

    function progressBar(p, width) {
        var filled = Math.floor(p * width / 100);
        var result = "";
        for (var i = 0; i < width; i++) { result += i < filled ? "#" : "-"; }
        return result;
    }

}
