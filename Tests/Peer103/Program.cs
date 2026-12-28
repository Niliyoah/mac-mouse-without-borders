// Use the upstream PowerToys v0.103.3551 AuthenticatedStream verbatim.
// A small console peer supplies only the app-level frames exercised here.
using System.Buffers.Binary;
using System.Diagnostics;
using System.Net;
using System.Net.Sockets;
using System.Security.Cryptography;
using System.Text;
using MouseWithoutBorders.Core;

static class Peer
{
    static void Require(bool condition)
    {
        if (!condition) throw new InvalidDataException("Unexpected fixture frame");
    }

    static byte[] Frame(int type, int size, string key = null)
    {
        byte[] data = new byte[size];
        data[0] = (byte)type;
        data[4] = 23;
        data[8] = 83;
        if (size == 64) Encoding.ASCII.GetBytes("WINTEST".PadRight(32)).CopyTo(data, 32);
        if (key != null)
        {
            var hash = Encoding.ASCII.GetBytes(key.PadRight(32, '\0'));
            for (int i = 0; i <= 50000; i++) hash = SHA512.HashData(hash);
            int magic = (hash[0] << 7) + hash[1];
            data[2] = (byte)magic;
            data[3] = (byte)(magic >> 8);
            for (int i = 2; i < 32; i++) data[1] += data[i];
        }
        return data;
    }

    static byte[] Read(Stream stream, int count)
    {
        byte[] bytes = new byte[count];
        stream.ReadExactly(bytes);
        return bytes;
    }

    static void CheckFrame(Stream stream, byte type, string key = null)
    {
        var frame = Read(stream, 64);
        Require(frame[0] == type && frame[8] == 2 && Encoding.ASCII.GetString(frame, 32, 32).Trim() == "LOCALTEST");
        if (key == null) Require(frame[1] == 0 && frame[2] == 0 && frame[3] == 0);
        else
        {
            Require(frame[2..4].SequenceEqual(Frame(type, 64, key)[2..4]));
            Require((byte)frame[2..32].Sum(x => (int)x) == frame[1]);
        }
    }

    static void Clipboard(TcpClient tcp, string scenario, string key)
    {
        bool inbound = scenario is "incomingPush" or "incomingPull";
        using var clip = AuthenticatedStream.Open(tcp.GetStream(), inbound, true, key);
        bool push = scenario is "push" or "file" or "incomingPull";
        var identity = Frame(scenario == "incomingPush" ? 79 : 69, 64);
        if (scenario == "mismatchedPeer") identity[8] = 84;
        clip.Write(identity);
        CheckFrame(clip, push && !inbound ? (byte)79 : (byte)69);
        if (scenario == "mismatchedPeer") return;
        var data = Enumerable.Range(0, 70003).Select(i => (byte)i).ToArray();
        if (push)
        {
            clip.CompleteWriting();
            string header = Encoding.Unicode.GetString(Read(clip, 1024)).TrimEnd('\0');
            Require(scenario != "file" ? header == "70003*text" : header.StartsWith("70003*/MWB/image-") && header.EndsWith(".bin"));
            Require(Read(clip, data.Length).SequenceEqual(data));
            Require(clip.ReadByte() == -1);
        }
        else
        {
            Require(clip.ReadByte() == -1);
            var header = new byte[1024];
            Encoding.Unicode.GetBytes("70003*text").CopyTo(header, 0);
            clip.Write(header);
            clip.Write(data);
            if (scenario != "truncated") clip.CompleteWriting();
        }
    }

    static void Run(string scenario, string executable)
    {
        using var deadline = new CancellationTokenSource(TimeSpan.FromSeconds(15));
        using var server = new TcpListener(IPAddress.Loopback, 0);
        server.Start();
        string key = Convert.ToHexString(RandomNumberGenerator.GetBytes(8));
        var args = new ProcessStartInfo(executable) { UseShellExecute = false, RedirectStandardOutput = true };
        args.ArgumentList.Add(scenario);
        args.ArgumentList.Add(((IPEndPoint)server.LocalEndpoint).Port.ToString());
        args.Environment["LOCAL_TEST_PAIRING"] = scenario == "wrongKey" ? Guid.NewGuid().ToString("N") : key;
        using var child = Process.Start(args);
        TcpClient Accept()
        {
            var conn = server.AcceptTcpClientAsync(deadline.Token).AsTask().GetAwaiter().GetResult();
            conn.ReceiveTimeout = conn.SendTimeout = 5000;
            return conn;
        }
        try
        {
            bool reverse = scenario == "return";
            using var socket = reverse ? new TcpClient() : Accept();
            if (reverse)
            {
                int port = int.Parse(child.StandardOutput.ReadLineAsync(deadline.Token).AsTask().GetAwaiter().GetResult());
                socket.Connect(IPAddress.Loopback, port);
                socket.ReceiveTimeout = socket.SendTimeout = 5000;
            }
            var transport = socket.GetStream();
            if (scenario is "unknown" or "forcedLegacy" or "wrongChannel" or "sameRole")
            {
                var hello = new byte[38];
                "MWB\x01"u8.CopyTo(hello);
                if (scenario == "unknown") hello[3] = 2;
                if (scenario == "wrongChannel") hello[4] = 1;
                if (scenario == "sameRole") hello[5] = 1;
                transport.Write(hello.AsSpan(0, 2));
                transport.Write(hello.AsSpan(2));
                try { Require(transport.ReadByte() == -1); }
                catch (IOException e) when (e.InnerException is SocketException { SocketErrorCode: SocketError.ConnectionReset }) {}
            }
            else if (scenario == "wrongKey")
            {
                bool rejected = false;
                try { using var bad = AuthenticatedStream.Open(transport, false, false, key); }
                catch (IOException) { rejected = true; }
                Require(rejected);
            }
            else
            {
                using var stream = AuthenticatedStream.Open(transport, reverse, false, key);
                var hello = Frame(126, 64, key);
                if (scenario == "badIdentity") hello = Frame(51, 64, key);
                stream.Write(hello.AsSpan(0, 17));
                stream.Write(hello.AsSpan(17));
                CheckFrame(stream, 126, key);
                if (scenario != "badIdentity") CheckFrame(stream, 51, key);
                if (scenario is "main" or "return" or "forcedModern" or "upgrade")
                {
                    var input = Frame(123, 32, key).Concat(Frame(122, 32, key)).ToArray();
                    stream.Write(input);
                    Require(Read(stream, input.Length).SequenceEqual(input));
                }
                else if (scenario is "incomingPush" or "incomingPull")
                {
                    int port = int.Parse(child.StandardOutput.ReadLineAsync(deadline.Token).AsTask().GetAwaiter().GetResult());
                    using var second = new TcpClient { ReceiveTimeout = 5000, SendTimeout = 5000 };
                    second.Connect(IPAddress.Loopback, port);
                    Clipboard(second, scenario, key);
                }
                else if (scenario == "remember")
                {
                    using var retry = Accept();
                    retry.GetStream().Write(new byte[4]);
                    Require(retry.GetStream().ReadByte() == -1);
                }
                else if (scenario != "badIdentity")
                {
                    using var second = Accept();
                    Clipboard(second, scenario, key);
                }
            }
            Require(child.WaitForExit(5000) && child.ExitCode == 0);
            Console.WriteLine("PASS PowerToys AuthenticatedStream " + scenario);
        }
        finally { if (!child.HasExited) child.Kill(); }
    }

    static void Main(string[] args)
    {
        foreach (string scenario in new[] { "main", "return", "forcedModern", "forcedLegacy", "unknown",
                 "sameRole", "wrongChannel", "wrongKey", "badIdentity", "remember",
                 "upgrade", "push", "fetch", "file", "truncated", "mismatchedPeer", "incomingPush", "incomingPull" })
            Run(scenario, args[0]);
    }
}

// The upstream socket overload references Windows settings. The test calls
// the stream overload with an ephemeral pairing key instead.
namespace MouseWithoutBorders.Core
{
    internal static class Encryption
    {
        internal static string MyKey => throw new NotSupportedException();
    }
}
