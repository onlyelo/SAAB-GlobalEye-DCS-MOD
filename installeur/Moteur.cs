// Installe, met à jour, répare et retire le mod GlobalEye dans Saved Games\DCS. Aucun affichage ici (voir Fenetre.cs).
// Un paquet .gepak contient des fichiers compressés mis bout à bout ; version.json dit où est chacun, avec sa taille et son empreinte SHA-256.
// Seuls les fichiers absents ou différents sont lus (sur le disque) ou téléchargés (par morceaux) : une mise à jour ne reprend que ce qui a changé.
using System; using System.Collections.Generic; using System.Diagnostics; using System.IO; using System.IO.Compression; using System.Linq; using System.Net; using System.Runtime.InteropServices;
using System.Security.Cryptography; using System.Text; using System.Threading; using System.Threading.Tasks; using System.Web.Script.Serialization;

public class Fichier { public string chemin, sha256, paquet; public long taille, debut, stocke; }
public class Outil { public string version, sha256, fichier; public long taille; }   // l'installeur lui-même, dans version.json
public class Version_ { public int format; public string version, date; public string[] notes; public Outil installeur; public Dictionary<string, string> paquets; public Fichier[] fichiers; }
public class Journal { public string version, date; public bool complet; public Dictionary<string, string> fichiers = new Dictionary<string, string>(); public bool Missions() { return fichiers.Keys.Any(c => c.StartsWith(Moteur.MISSIONS)); } }
public class Ennui : Exception { public Ennui(string m) : base(m) { } }

public class Moteur {
	public const string MOD = "Mods/aircraft/GlobalEye_FR/", DOC = MOD + "Doc/GlobalEye_notice.pdf", HOOK = "Scripts/Hooks/GlobalEyePasserelle.lua", MISSIONS = "Missions/GLOBALEYE_ESSAI_", INDEX = "version.json";
	public string dcs, origine = ""; public Version_ dispo; public Outil outil; public bool enLigne, missions; Uri index; public Action<string, double> avance = (t, x) => { }; public CancellationToken arret = CancellationToken.None;
	static readonly JavaScriptSerializer J = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };

	// ---------- où
	[DllImport("shell32.dll")] static extern int SHGetKnownFolderPath([MarshalAs(UnmanagedType.LPStruct)] Guid g, uint f, IntPtr t, out IntPtr p);
	public static string PartiesEnregistrees() {
		IntPtr p; if (SHGetKnownFolderPath(new Guid("4C5C32FF-BB9D-43b0-B5B4-2D72E54EAAA4"), 0, IntPtr.Zero, out p) == 0) { var s = Marshal.PtrToStringUni(p); Marshal.FreeCoTaskMem(p); return s; }
		return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), "Saved Games");
	}
	public static bool EstDcs(string d) { return Directory.Exists(Path.Combine(d, "Config")) && (File.Exists(Path.Combine(d, "Config", "options.lua")) || File.Exists(Path.Combine(d, "Logs", "dcs.log"))); }
	public static List<string> Dossiers() {
		var r = PartiesEnregistrees(); if (!Directory.Exists(r)) return new List<string>();
		return Directory.GetDirectories(r).Where(EstDcs).OrderBy(d => Path.GetFileName(d).Equals("DCS", StringComparison.OrdinalIgnoreCase) ? 0 : 1).ThenByDescending(d => File.GetLastWriteTime(Path.Combine(d, "Config", "options.lua"))).ToList();
	}
	public static bool DcsOuvert() { return Process.GetProcessesByName("DCS").Length > 0; }

	// ---------- garde-fou : aucun autre endroit ne peut être écrit ni effacé
	public static bool Permis(string c) {
		if (string.IsNullOrEmpty(c) || c.Contains("..") || c.Contains(":") || c.Contains("\\") || c.StartsWith("/") || c.EndsWith("/") || c.IndexOfAny(Path.GetInvalidPathChars()) >= 0) return false;
		return c.StartsWith(MOD) || c == HOOK || (c.StartsWith(MISSIONS) && c.EndsWith(".miz") && c.IndexOf('/', MISSIONS.Length) < 0);
	}
	string Ici(string c) { if (!Permis(c)) throw new Ennui("Chemin refusé : " + c); return Path.Combine(dcs, c.Replace('/', '\\')); }
	string CheminJournal { get { return Path.Combine(dcs, (MOD + "installation.json").Replace('/', '\\')); } }

	// ---------- état
	public Journal Installe() { try { return File.Exists(CheminJournal) ? J.Deserialize<Journal>(File.ReadAllText(CheminJournal, Encoding.UTF8)) : null; } catch { return null; } }
	public bool ModPresent() { return File.Exists(Ici(MOD + "entry.lua")); }
	void Noter(Journal j) { Directory.CreateDirectory(Path.GetDirectoryName(CheminJournal)); var t = CheminJournal + ".tmp"; File.WriteAllText(t, J.Serialize(j), new UTF8Encoding(false)); Remplacer(t, CheminJournal); }
	static void Remplacer(string t, string f) { if (File.Exists(f)) { File.SetAttributes(f, FileAttributes.Normal); File.Delete(f); } File.Move(t, f); }
	static string Empreinte(string f) { using (var h = SHA256.Create()) using (var s = new FileStream(f, FileMode.Open, FileAccess.Read, FileShare.Read, 1 << 20, FileOptions.SequentialScan)) return Hexa(h.ComputeHash(s)); }
	static string Hexa(byte[] b) { return BitConverter.ToString(b).Replace("-", "").ToLowerInvariant(); }

	// ---------- source : version.json à côté de l'installeur, sinon en ligne (adresse.txt)
	static HttpWebRequest Demande(Uri u) { if (u.Scheme != "https" && !u.IsLoopback) throw new Ennui("Adresse refusée, il faut du https : " + u); ServicePointManager.SecurityProtocol |= SecurityProtocolType.Tls12; var r = (HttpWebRequest)WebRequest.Create(u); r.UserAgent = "GlobalEye-Installeur"; r.Timeout = 20000; r.ReadWriteTimeout = 30000; r.CachePolicy = new System.Net.Cache.RequestCachePolicy(System.Net.Cache.RequestCacheLevel.NoCacheNoStore); return r; }
	static Version_ Verifier(Version_ v) {
		if (v == null || v.fichiers == null || v.paquets == null) throw new Ennui("Liste de fichiers illisible.");
		if (v.format != 1) throw new Ennui("Cette version demande un installeur plus récent.");
		foreach (var f in v.fichiers) if (!Permis(f.chemin) || !v.paquets.ContainsKey(f.paquet) || f.taille < 0 || f.debut < 0 || f.stocke < 0) throw new Ennui("Liste de fichiers refusée : " + f.chemin);
		return v;
	}
	static int[] Numero(string v) { return (v ?? "0").Split('.', '-').Select(x => { int n; return int.TryParse(x, out n) ? n : 0; }).ToArray(); }
	public static int Comparer(string a, string b) { var x = Numero(a); var y = Numero(b); for (int i = 0; i < Math.Max(x.Length, y.Length); i++) { int d = (i < x.Length ? x[i] : 0) - (i < y.Length ? y[i] : 0); if (d != 0) return d; } return 0; }
	public void Chercher(string dossier, string adresse) {
		Version_ local = null, loin = null; string souci = null; outil = null;
		var f = Path.Combine(dossier, INDEX);
		if (File.Exists(f)) try { local = Verifier(J.Deserialize<Version_>(File.ReadAllText(f, Encoding.UTF8))); } catch (Exception e) { souci = e.Message; }
		if (!string.IsNullOrEmpty(adresse)) try { index = new Uri(adresse); using (var r = Demande(index).GetResponse()) using (var s = new StreamReader(r.GetResponseStream(), Encoding.UTF8)) { var v = J.Deserialize<Version_>(s.ReadToEnd()); var o = v == null ? null : v.installeur; if (o != null && !string.IsNullOrEmpty(o.fichier) && o.taille > 0 && o.taille < 50 << 20 && Comparer(o.version, MaVersion) > 0) outil = o; loin = Verifier(v); } } catch (Ennui e) { souci = e.Message; } catch (Exception) { souci = souci ?? "Serveur de mise à jour injoignable."; }
		enLigne = loin != null && (local == null || Comparer(loin.version, local.version) > 0);
		dispo = enLigne ? loin : local; origine = dossier;
		if (dispo == null) throw new Ennui(souci ?? "Aucun paquet trouvé : gardez l'installeur dans le même dossier que les fichiers .gepak.");
	}
	// ---------- mise à jour de l'installeur lui-même : le nouvel exe prend la place de l'ancien, qui est effacé au lancement suivant
	public static string Moi { get { return System.Reflection.Assembly.GetExecutingAssembly().Location; } }
	public static string MaVersion { get { return System.Reflection.Assembly.GetExecutingAssembly().GetName().Version.ToString(); } }
	public void MettreAJourOutil() {
		var o = outil; string moi = Moi, neuf = moi + ".nouveau", vieux = moi + ".ancien"; if (o == null) throw new Ennui("L'installeur est déjà à jour.");
		try {
			using (var h = SHA256.Create()) {
				using (var r = Demande(new Uri(index, o.fichier)).GetResponse()) using (var b = new Borne(r.GetResponseStream(), o.taille)) using (var f = new FileStream(neuf, FileMode.Create, FileAccess.Write, FileShare.None)) using (var c = new CryptoStream(f, h, CryptoStreamMode.Write)) {
					var t = new byte[1 << 16]; long n = 0; int k; while (n < o.taille && (k = b.Read(t, 0, t.Length)) > 0) { arret.ThrowIfCancellationRequested(); c.Write(t, 0, k); n += k; avance("Téléchargement de l'installeur", (double)n / o.taille); }
				}
				if (Hexa(h.Hash) != (o.sha256 ?? "").ToLowerInvariant()) throw new Ennui("Le nouvel installeur est arrivé abîmé : rien n'a été changé.");
			}
			if (File.Exists(vieux)) File.Delete(vieux); File.Move(moi, vieux); try { File.Move(neuf, moi); } catch { File.Move(vieux, moi); throw; }
		} finally { try { if (File.Exists(neuf)) File.Delete(neuf); } catch { } }
	}
	public static void ApresMiseAJour(int pid) {
		try { using (var p = Process.GetProcessById(pid)) p.WaitForExit(15000); } catch { }
		for (int i = 0; i < 10 && File.Exists(Moi + ".ancien"); i++) try { File.Delete(Moi + ".ancien"); } catch { Thread.Sleep(300); }
	}
	Fichier[] Voulus() { return dispo.fichiers.Where(f => missions || !f.chemin.StartsWith(MISSIONS)).ToArray(); }   // missions d'essai : au choix
	Stream Ouvrir(string paquet, long debut, long n) {
		if (!enLigne) {
			var f = Path.Combine(origine, Path.GetFileName(paquet)); if (!File.Exists(f)) throw new Ennui("Il manque le fichier " + Path.GetFileName(paquet) + " à côté de l'installeur.");
			var s = new FileStream(f, FileMode.Open, FileAccess.Read, FileShare.Read, 1 << 20); s.Position = debut; return s;
		}
		var q = Demande(new Uri(index, dispo.paquets[paquet]));   // nom seul : à côté de version.json ; adresse entière : ailleurs (Releases de GitHub)
		 q.AddRange(debut, debut + n - 1); var r = (HttpWebResponse)q.GetResponse();
		if (r.StatusCode != HttpStatusCode.PartialContent) { r.Close(); throw new IOException("le serveur ne sait pas envoyer un morceau de fichier"); }
		return r.GetResponseStream();
	}

	// ---------- installer, mettre à jour, réparer
	public List<Fichier> Manquants(double jusqua) {
		var L = new List<Fichier>(); var tous = Voulus(); long fait = 0, total = Math.Max(1, tous.Sum(f => f.taille)); var verrou = new object();
		Parallel.ForEach(tous, new ParallelOptions { MaxDegreeOfParallelism = 4, CancellationToken = arret }, f => {
			var p = Ici(f.chemin); var i = new FileInfo(p); bool bon = i.Exists && i.Length == f.taille && Empreinte(p) == f.sha256;
			lock (verrou) { if (!bon) L.Add(f); fait += f.taille; avance("Vérification des fichiers", jusqua * fait / total); }
		});
		return L.OrderBy(f => f.paquet, StringComparer.Ordinal).ThenBy(f => f.debut).ToList();
	}
	public int Installer() {
		if (DcsOuvert()) throw new Ennui("DCS est ouvert. Fermez-le, puis recommencez.");
		var avant = Installe(); const double V = .12; var L = Manquants(V);
		var disque = new DriveInfo(Path.GetPathRoot(Path.GetFullPath(dcs))); long besoin = L.Sum(f => f.taille) + (200L << 20);
		if (disque.AvailableFreeSpace < besoin) throw new Ennui(string.Format("Place insuffisante sur {0} : il faut {1:0.0} Go libres.", disque.Name, besoin / 1e9));
		var j = new Journal { version = dispo.version, date = DateTime.Now.ToString("yyyy-MM-dd HH:mm"), complet = false };
		if (avant != null) foreach (var f in avant.fichiers) if (Permis(f.Key)) j.fichiers[f.Key] = f.Value;
		if (avant == null && ModPresent()) Ranger();
		var deja = new HashSet<string>(L.Select(f => f.chemin)); foreach (var f in Voulus()) if (!deja.Contains(f.chemin)) j.fichiers[f.chemin] = f.sha256;
		foreach (var f in L) { string vieux; j.fichiers[f.chemin] = f.sha256 + (j.fichiers.TryGetValue(f.chemin, out vieux) ? "," + vieux : ""); } Noter(j);   // en route : ancienne ou nouvelle empreinte
		long fait = 0, total = Math.Max(1, L.Sum(f => f.stocke)); int k = 0, essais = 0; var montre = Stopwatch.StartNew();
		while (k < L.Count) {
			int fin = k; while (fin + 1 < L.Count && L[fin + 1].paquet == L[k].paquet && L[fin + 1].debut == L[fin].debut + L[fin].stocke) fin++;   // fichiers voisins : une seule lecture
			try {
				using (var s = Ouvrir(L[k].paquet, L[k].debut, L[fin].debut + L[fin].stocke - L[k].debut))
					for (; k <= fin; k++) { arret.ThrowIfCancellationRequested(); Poser(s, L[k]); fait += L[k].stocke; essais = 0;
						var reste = ""; if (enLigne && montre.Elapsed.TotalSeconds > 4) { double v = fait / montre.Elapsed.TotalSeconds; reste = string.Format("  ·  {0:0.0} Mo/s", v / 1e6); }
						avance(string.Format("{0}  ·  {1:0} sur {2:0} Mo{3}", enLigne ? "Téléchargement" : "Copie", fait / 1e6, total / 1e6, reste), V + (1 - V) * fait / total); }
			}
			catch (Exception e) {
				if (e is OperationCanceledException || e is Ennui || e is UnauthorizedAccessException || !enLigne || ++essais > 4) throw;
				avance("Connexion perdue, nouvel essai…", V + (1 - V) * fait / total); if (arret.WaitHandle.WaitOne(2000 * essais)) throw new OperationCanceledException();
			}
		}
		// fichiers d'une ancienne version qui ne servent plus, et missions d'essai décochées : seulement ceux que l'installeur avait posés, et restés intacts
		var garde = new HashSet<string>(Voulus().Select(f => f.chemin), StringComparer.OrdinalIgnoreCase);
		foreach (var f in j.fichiers.Where(x => !garde.Contains(x.Key)).ToList()) { Effacer(f.Key, f.Value); j.fichiers.Remove(f.Key); }
		foreach (var f in Voulus()) j.fichiers[f.chemin] = f.sha256; j.complet = true; Noter(j); avance("Terminé", 1); return L.Count;
	}
	void Poser(Stream s, Fichier f) {
		var p = Ici(f.chemin); Directory.CreateDirectory(Path.GetDirectoryName(p)); var t = p + ".tmp";
		try {
			using (var b = new Borne(s, f.stocke)) { using (var h = SHA256.Create()) {
				using (var o = new FileStream(t, FileMode.Create, FileAccess.Write, FileShare.None, 1 << 20)) using (var c = new CryptoStream(o, h, CryptoStreamMode.Write)) using (var d = new DeflateStream(b, CompressionMode.Decompress, true)) d.CopyTo(c, 1 << 18);
				b.Finir(); if (Hexa(h.Hash) != f.sha256) throw new IOException("fichier abîmé : " + f.chemin); } }
			Remplacer(t, p);
		} finally { try { if (File.Exists(t)) File.Delete(t); } catch { } }
	}
	// Ancienne version posée à la main : ce qui n'est pas dans la nouvelle est mis de côté, jamais effacé (les livrées restent en place)
	void Ranger() {
		var racine = Path.Combine(dcs, MOD.Replace('/', '\\').TrimEnd('\\')); var garde = new HashSet<string>(dispo.fichiers.Select(f => f.chemin), StringComparer.OrdinalIgnoreCase); var la = Path.Combine(dcs, "GlobalEye_ancienne_version_" + DateTime.Now.ToString("yyyy-MM-dd_HHmmss"));
		foreach (var f in Directory.GetFiles(racine, "*", SearchOption.AllDirectories)) {
			var c = f.Substring(racine.Length + 1).Replace('\\', '/'); if (garde.Contains(MOD + c) || c.StartsWith("Liveries/")) continue;
			var d = Path.Combine(la, c.Replace('/', '\\')); Directory.CreateDirectory(Path.GetDirectoryName(d)); File.Move(f, d);
		}
	}
	bool Effacer(string c, string sha) {
		if (!Permis(c)) return false; var p = Ici(c); if (!File.Exists(p)) return true; if (!sha.Contains(Empreinte(p))) return false;   // changé par le joueur : on n'y touche pas
		File.SetAttributes(p, FileAttributes.Normal); File.Delete(p); Vider(Path.GetDirectoryName(p)); return true;
	}
	void Vider(string d) { var bas = Path.Combine(dcs, "Mods", "aircraft"); while (d.Length > bas.Length && d.StartsWith(bas, StringComparison.OrdinalIgnoreCase) && Directory.Exists(d) && !Directory.EnumerateFileSystemEntries(d).Any()) { Directory.Delete(d); d = Path.GetDirectoryName(d); } }
	// ---------- retirer : rend les fichiers laissés en place car modifiés par le joueur
	public List<string> Retirer() {
		if (DcsOuvert()) throw new Ennui("DCS est ouvert. Fermez-le, puis recommencez.");
		var j = Installe(); if (j == null) throw new Ennui("Cette copie du mod n'a pas été posée par l'installeur."); var reste = new List<string>(); int n = 0;
		foreach (var f in j.fichiers) { arret.ThrowIfCancellationRequested(); if (!Effacer(f.Key, f.Value)) reste.Add(f.Key); avance("Désinstallation", (double)++n / j.fichiers.Count); }
		var d = Path.GetDirectoryName(CheminJournal); if (File.Exists(CheminJournal)) File.Delete(CheminJournal); Vider(d); return reste;
	}
	// ---------- notice : celle du mod installé, sinon tirée du paquet
	public string Notice() {
		var p = Ici(DOC); if (File.Exists(p)) return p; var f = dispo == null ? null : dispo.fichiers.FirstOrDefault(x => x.chemin == DOC); if (f == null) throw new Ennui("La notice n'est pas dans cette version.");
		var t = Path.Combine(Path.GetTempPath(), "GlobalEye_notice_" + f.sha256.Substring(0, 8) + ".pdf"); if (File.Exists(t) && Empreinte(t) == f.sha256) return t;
		using (var s = Ouvrir(f.paquet, f.debut, f.stocke)) using (var b = new Borne(s, f.stocke)) using (var d = new DeflateStream(b, CompressionMode.Decompress)) using (var o = File.Create(t)) d.CopyTo(o);
		if (Empreinte(t) != f.sha256) throw new Ennui("La notice est abîmée."); return t;
	}
}
// Lit exactement n octets d'un flux, sans le fermer
class Borne : Stream {
	readonly Stream s; long n; public Borne(Stream s, long n) { this.s = s; this.n = n; }
	public override int Read(byte[] b, int d, int c) { if (n <= 0) return 0; int r = s.Read(b, d, (int)Math.Min(c, n)); if (r <= 0) throw new IOException("données incomplètes"); n -= r; return r; }
	public void Finir() { var b = new byte[4096]; while (n > 0) Read(b, 0, b.Length); }
	public override bool CanRead { get { return true; } } public override bool CanSeek { get { return false; } } public override bool CanWrite { get { return false; } } public override long Length { get { return n; } }
	public override long Position { get { return 0; } set { throw new NotSupportedException(); } } public override void Flush() { } public override long Seek(long o, SeekOrigin w) { throw new NotSupportedException(); } public override void SetLength(long v) { throw new NotSupportedException(); } public override void Write(byte[] b, int d, int c) { throw new NotSupportedException(); }
}
