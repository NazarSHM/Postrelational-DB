using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

namespace IoTMonitor
{
    // An object describing where a device is installed.
    public class Location
    {
        public string Building { get; }
        public string Room { get; }

        public Location(string building, string room)
        {
            Building = building;
            Room = room;
        }

        public string GetDescription() => $"{Building}, room {Room}";
    }

    // Abstract base class: common properties and behaviour of IoT devices.
    public abstract class Device
    {
        public string SerialNumber { get; }
        public string Name { get; }
        public Location Location { get; }
        public bool IsOnline { get; private set; }

        // A read-only view of an array of simple types.
        public IReadOnlyList<string> Tags { get; }

        protected Device(string serialNumber, string name, Location location,
            params string[] tags)
        {
            SerialNumber = serialNumber;
            Name = name;
            Location = location;
            Tags = Array.AsReadOnly((string[])tags.Clone());
        }

        public void Connect() => IsOnline = true;
        public void Disconnect() => IsOnline = false;

        protected string GetDeviceInfo()
        {
            string status = IsOnline ? "Online" : "Offline";
            return $"{SerialNumber} | {Name} | {Location.GetDescription()} | " +
                   $"{status} | Tags: {string.Join(", ", Tags)}";
        }

        public abstract string GetStatus();
    }

    public class Sensor : Device
    {
        public string Unit { get; }
        public DateTime? LastReadingAt { get; private set; }

        private readonly List<double> _readings = new List<double>();
        public IReadOnlyList<double> Readings => _readings.AsReadOnly();

        // A private property and method implement sensor calibration.
        private double CalibrationOffset { get; }

        public Sensor(string serialNumber, string name, Location location,
            string unit, double calibrationOffset, params string[] tags)
            : base(serialNumber, name, location, tags)
        {
            if (!double.IsFinite(calibrationOffset))
                throw new ArgumentOutOfRangeException(nameof(calibrationOffset));

            Unit = unit;
            CalibrationOffset = calibrationOffset;
        }

        private double Calibrate(double rawValue)
        {
            return Math.Round(rawValue + CalibrationOffset, 2);
        }

        // Overload 1: automatically use the current time.
        public void RecordReading(double rawValue)
        {
            RecordReading(rawValue, DateTime.Now);
        }

        // Overload 2: accept the measurement time explicitly.
        public void RecordReading(double rawValue, DateTime measuredAt)
        {
            if (!IsOnline)
                throw new InvalidOperationException("The sensor is offline.");

            if (!double.IsFinite(rawValue))
                throw new ArgumentOutOfRangeException(nameof(rawValue));

            double value = Calibrate(rawValue);
            if (!double.IsFinite(value))
                throw new ArgumentOutOfRangeException(nameof(rawValue));

            _readings.Add(value);
            LastReadingAt = measuredAt;
        }

        public double GetAverageReading()
        {
            if (_readings.Count == 0)
                throw new InvalidOperationException("There are no readings.");

            return _readings.Average();
        }

        public override string GetStatus()
        {
            string last = _readings.Count == 0
                ? "No readings"
                : $"{_readings[_readings.Count - 1]:F1} {Unit}";

            return $"{GetDeviceInfo()} | Last reading: {last}";
        }
    }

    public class Actuator : Device
    {
        public int PowerWatts { get; }
        public bool IsActive { get; private set; }

        public Actuator(string serialNumber, string name, Location location,
            int powerWatts, params string[] tags)
            : base(serialNumber, name, location, tags)
        {
            if (powerWatts <= 0)
                throw new ArgumentOutOfRangeException(nameof(powerWatts));

            PowerWatts = powerWatts;
        }

        public void SetActive(bool active)
        {
            if (active && !IsOnline)
                throw new InvalidOperationException("The actuator is offline.");

            IsActive = active;
        }

        public override string GetStatus()
        {
            string state = IsActive ? "ON" : "OFF";
            return $"{GetDeviceInfo()} | {PowerWatts} W | State: {state}";
        }
    }

    public class DeviceHub
    {
        public string Name { get; }

        private readonly List<Device> _devices = new List<Device>();
        public IReadOnlyList<Device> Devices => _devices.AsReadOnly();

        public DeviceHub(string name)
        {
            Name = name;
        }

        public void AddDevice(Device device)
        {
            if (_devices.Any(d => d.SerialNumber == device.SerialNumber))
                throw new InvalidOperationException("Duplicate serial number.");

            _devices.Add(device);
        }

        public void PrintStatus()
        {
            Console.WriteLine($"{Name} - {Devices.Count} devices");

            // Polymorphism: the correct implementation is selected at runtime.
            foreach (Device device in Devices)
                Console.WriteLine(device.GetStatus());
        }
    }

    internal static class Program
    {
        private static void Main()
        {
            CultureInfo.CurrentCulture = CultureInfo.InvariantCulture;

            Console.WriteLine("Practice 1 - OOP: IoT Device Management");
            Console.WriteLine();

            var location = new Location("Home Lab", "101");
            var sensor = new Sensor("S001", "Temperature sensor",
                location, "C", 0.5, "temperature", "indoor");
            var actuator = new Actuator("A001", "Smart plug",
                location, 2000, "power", "indoor");
            var hub = new DeviceHub("Home Hub");

            hub.AddDevice(sensor);
            hub.AddDevice(actuator);

            sensor.Connect();
            actuator.Connect();

            // Call both overloads and populate the simple-type collection.
            sensor.RecordReading(22.0, new DateTime(2026, 12, 17, 12, 0, 0));
            sensor.RecordReading(24.0);
            actuator.SetActive(true);

            hub.PrintStatus();
            Console.WriteLine();
            Console.WriteLine($"Average temperature: {sensor.GetAverageReading():F1} C");
            Console.WriteLine($"Readings: {sensor.Readings.Count}");
            Console.WriteLine($"Last reading time set: {sensor.LastReadingAt.HasValue}");

            // Demonstrate a change in state.
            actuator.SetActive(false);
            actuator.Disconnect();
            sensor.Disconnect();

            Console.WriteLine();
            Console.WriteLine("After disconnecting:");
            hub.PrintStatus();

            // Basic runtime checks; they execute when the application is run.
            Ensure(hub.Devices.Count == 2, "Two devices registered.");
            Ensure(sensor.Readings.Count == 2, "Two readings recorded.");
            Ensure(Math.Abs(sensor.GetAverageReading() - 23.5) < 0.000001,
                "Sensor calibration and average calculation.");
            Ensure(sensor.LastReadingAt.HasValue, "Measurement time recorded.");
            Ensure(!actuator.IsActive && !actuator.IsOnline && !sensor.IsOnline,
                "Devices disconnected and actuator switched off.");

            Console.WriteLine();
            Console.WriteLine("All checks passed.");
        }

        private static void Ensure(bool condition, string message)
        {
            if (!condition)
                throw new InvalidOperationException("Check failed: " + message);
        }
    }
}
