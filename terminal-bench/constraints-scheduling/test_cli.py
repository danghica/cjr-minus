"""File-boundary regression tests. All calendars are temporary and generated here."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

APP = Path(__file__).resolve().parent
BINARY = APP.parents[1] / ".lake/build/bin/schedule"
NATIVE = os.environ.get("SCHEDULE_NATIVE")


def calendar(*events):
    lines = ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Test//EN"]
    for start, end in events:
        lines.extend(["BEGIN:VEVENT", "DTEND:" + end, "DTSTART:" + start, "END:VEVENT"])
    return ("\r\n".join(lines + ["END:VCALENDAR"]) + "\r\n").encode()


class SchedulerTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.dir = Path(tmp.name)
        self.output = self.dir / "scheduled.ics"
        self.config = self.dir / "roster.json"
        self.window = {"days": [1, 2, 3, 4, 5, 6, 7], "opens": "00:00", "closes": "24:00"}
        self.roster = dict(startUTC="20320301T100000Z", endUTC="20320301T120000Z",
                           durationMinutes=17, title="Other meeting", organizer="o@example.org",
                           businessHours=[self.window], priorities=[], attendees=[])
        self.add_person("one")

    def add_person(self, name, *events):
        person = dict(email=name + "@example.org", calendar=name + ".ics", availability=[self.window])
        (self.dir / person["calendar"]).write_bytes(calendar(*events))
        self.roster["attendees"].append(person)
        return person

    def invoke(self, expected=0, output=None):
        self.config.write_text(json.dumps(self.roster))
        sources = [self.dir / p["calendar"] for p in self.roster["attendees"]]
        originals = {path: path.read_bytes() for path in sources}
        args = [BINARY, "--roster", self.config, "--output", output or self.output]
        if NATIVE:
            args.extend(["--native", NATIVE])
        result = subprocess.run(args,
                                capture_output=True, text=True, check=False)
        self.assertEqual(result.returncode, expected, result.stderr)
        self.assertEqual(originals, {path: path.read_bytes() for path in sources})
        if expected:
            return result.stderr
        data = self.output.read_bytes()
        self.assertTrue(data.startswith(b"BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:"))
        self.assertTrue(data.endswith(b"END:VEVENT\r\nEND:VCALENDAR\r\n"))
        self.assertNotIn(b"\n", data.replace(b"\r\n", b""))
        self.assertTrue(all(len(line) <= 75 for line in data.split(b"\r\n")))
        rows = data.replace(b"\r\n ", b"").decode().splitlines()
        self.assertEqual(rows.count("BEGIN:VEVENT"), 1)
        self.assertEqual([s[16:] for s in rows if s.startswith("ATTENDEE:mailto:")],
                         [p["email"] for p in self.roster["attendees"]])
        return rows

    def test_arbitrary_roster_seconds_and_folded_input(self):
        for i in range(7):
            self.add_person("guest" + str(i))
        path = self.dir / "guest6.ics"
        path.write_bytes(calendar(("20320229T230000Z", "20320301T100001Z")).replace(
            b"100001Z", b"10\r\n 0001Z").replace(b"\r\n", b"\n"))
        self.roster["title"] = "a,b;日本語" * 20
        rows = self.invoke()
        self.assertIn("DTSTART:20320301T100100Z", rows)
        self.assertIn("DTEND:20320301T101800Z", rows)
        self.assertIn("SUMMARY:" + "a\\,b\\;日本語" * 20, rows)

    def test_preference_order_is_data(self):
        self.roster["attendees"][0]["preferences"] = [
            dict(tier="early", windows=[dict(self.window, closes="10:30")]),
            dict(tier="late", windows=[dict(self.window, opens="11:30")])]
        self.roster["priorities"] = ["late", "early"]
        self.assertIn("DTSTART:20320301T113000Z", self.invoke())
        self.roster["priorities"].reverse()
        self.assertIn("DTSTART:20320301T100000Z", self.invoke())

    def test_buffer_touching_and_infeasibility(self):
        self.roster.update(startUTC="20320301T164500Z", endUTC="20320301T173000Z", durationMinutes=30)
        self.roster["attendees"][0]["buffer"] = dict(after="16:45", minutes=15)
        path = self.dir / "one.ics"
        path.write_bytes(calendar(("20320301T160000Z", "20320301T164500Z")))
        self.assertIn("DTSTART:20320301T170000Z", self.invoke())
        retained = self.output.read_bytes()
        path.write_bytes(calendar(("20320301T160000Z", "20320301T164500Z"),
                                  ("20320301T174459Z", "20320301T190000Z")))
        self.assertIn("No feasible", self.invoke(2))
        self.assertEqual(self.output.read_bytes(), retained)

    def test_invalid_inputs_and_aliases(self):
        src = self.dir / "one.ics"
        src.write_bytes(calendar(("20320301T100000Z", "20320301T110000Z")).replace(
            b"END:VEVENT", b"RRULE:FREQ=DAILY\r\nEND:VEVENT"))
        self.assertIn("RRULE", self.invoke(1))
        self.assertFalse(self.output.exists())
        src.write_bytes(calendar())
        for alias in [src, self.dir / "symlink", self.dir / "hardlink"]:
            if alias.name == "symlink":
                alias.symlink_to(src)
            if alias.name == "hardlink":
                os.link(src, alias)
            self.assertIn("aliases", self.invoke(1, alias))
        self.roster["attendees"] = []
        self.assertIn("at least one", self.invoke(1))

    def test_malformed_interval_is_an_error(self):
        path = self.dir / "one.ics"
        valid = calendar(("20320301T100000Z", "20320301T110000Z"))
        for old, new in [
            (b"20320301T100000Z", b"20320230T100000Z"),
            (b"20320301T110000Z", b"20320301T095959Z"),
            (b"DTEND:", b"DTEND;TZID=Europe/London:"),
            (b"DTSTART:", b"DTEND:"),
            (b"END:VEVENT", b"BEGIN:VEVENT"),
        ]:
            with self.subTest(new=new):
                path.write_bytes(valid.replace(old, new))
                self.invoke(1)
                self.assertFalse(self.output.exists())

    def test_utf8_calendar_lines(self):
        path = self.dir / "one.ics"
        original = calendar()
        path.write_bytes(original.replace(b"END:VCALENDAR", "X-NOTE:é日本🙂\r\nEND:VCALENDAR".encode()))
        self.invoke()
        path.write_bytes(original.replace(b"END:VCALENDAR", b"X-NOTE:\xed\xa0\x80\r\nEND:VCALENDAR"))
        self.assertIn("invalid UTF-8", self.invoke(1))

    def test_many_attendees_share_a_single_feasible_minute(self):
        self.roster["endUTC"] = "20320301T101700Z"
        for i in range(99):
            self.roster["attendees"].append(dict(self.roster["attendees"][0], email=f"p{i}@example.org"))
        self.assertIn("DTSTART:20320301T100000Z", self.invoke())

    def test_benchmark_as_an_ordinary_roster(self):
        self.roster = json.loads((APP / "benchmark.json").read_text())
        for entry in self.roster["attendees"]:
            entry["calendar"] = Path(entry["calendar"]).name
            (self.dir / entry["calendar"]).write_bytes(calendar())
        self.assertIn("DTSTART:20240116T100000Z", self.invoke())


if __name__ == "__main__":
    unittest.main()
