// Fenêtre de l'installeur (dessin : Fenetre.xaml) et mode sans fenêtre pour les essais : --dcs <dossier> --paquets <dossier> --source <adresse> --installer [--missions | --sans-missions] | --retirer | --etat | --outil | --capture <image.png> <vue>
using System; using System.Diagnostics; using System.IO; using System.Linq; using System.Reflection; using System.Threading; using System.Threading.Tasks; using System.Windows; using System.Windows.Controls; using System.Windows.Input; using System.Windows.Markup; using System.Windows.Media; using System.Windows.Media.Animation; using System.Windows.Media.Imaging;

public class Fenetre {
	readonly Window w; readonly Moteur m; readonly string source; string mode = ""; CancellationTokenSource stop; bool occupe, sur, remplit, plusTard; string annonce;
	T Q<T>(string n) where T : class { return (T)w.FindName(n); }
	public static Stream Interne(string n) { return Assembly.GetExecutingAssembly().GetManifestResourceStream(n); }
	public static BitmapImage Image(string n) { var i = new BitmapImage(); i.BeginInit(); i.StreamSource = Interne(n); i.CacheOption = BitmapCacheOption.OnLoad; i.EndInit(); i.Freeze(); return i; }

	public Fenetre(Moteur m, string source) {
		this.m = m; this.source = source; w = (Window)XamlReader.Load(Interne("Fenetre.xaml")); w.Icon = Image("icone.png");
		Q<Border>("Photo").Background = new ImageBrush(Image("fond.jpg")) { Stretch = Stretch.UniformToFill };
		w.MouseLeftButtonDown += (s, e) => { if (e.ButtonState == MouseButtonState.Pressed) w.DragMove(); };
		Q<Button>("Reduire").Click += (s, e) => w.WindowState = WindowState.Minimized; Q<Button>("Fermer").Click += (s, e) => w.Close();
		w.Closing += (s, e) => { if (occupe) { e.Cancel = true; Arreter(); } };
		Q<Button>("Agir").Click += (s, e) => { if (occupe) Arreter(); else if (mode == "relire") Chercher(); else if (mode == "dossier") Choisir(); else if (mode == "fini") w.Close(); else if (mode == "outil") MettreAJourOutil(); else Installer(); };
		Q<Button>("Passer").Click += (s, e) => { plusTard = true; Etat(); };
		RoutedEventHandler choix = (s, e) => { if (remplit || occupe) return; m.missions = Q<CheckBox>("Missions").IsChecked == true; Etat(); }; Q<CheckBox>("Missions").Checked += choix; Q<CheckBox>("Missions").Unchecked += choix;
		Q<Button>("Changer").Click += (s, e) => Choisir(); Q<Button>("Doc").Click += (s, e) => OuvrirDoc(); Q<Button>("Retirer").Click += (s, e) => Retirer();
		m.avance = (t, x) => w.Dispatcher.BeginInvoke(new Action(() => { if (occupe) { Q<TextBlock>("Detail").Text = t; Barre(x); } }));
	}
	public Window Vue { get { return w; } }
	void Dire(string titre, string detail, string action, bool actif = true) { Q<TextBlock>("Titre").Text = titre; Q<TextBlock>("Detail").Text = detail; var b = Q<Button>("Agir"); b.Content = action; b.IsEnabled = actif; b.Style = (Style)w.Resources[occupe ? "Base" : "Action"]; }
	void Barre(double x) { var b = Q<Border>("Barre"); double l = 878 * Math.Max(0, Math.Min(1, x)); b.BeginAnimation(FrameworkElement.WidthProperty, null); b.Width = l; }
	void Boutons(bool libre) { Q<CheckBox>("Missions").IsEnabled = libre && m.dcs != null; foreach (var n in new[] { "Changer", "Retirer", "Doc" }) Q<Button>(n).IsEnabled = libre; if (libre) { Q<Button>("Retirer").IsEnabled = m.dcs != null && m.Installe() != null; Q<Button>("Doc").IsEnabled = m.dcs != null && (m.dispo != null || File.Exists(Path.Combine(m.dcs, Moteur.DOC))); } }

	public void Demarrer() { if (m.dcs == null) m.dcs = Moteur.Dossiers().FirstOrDefault(); Relire(); Etat(); Chercher(); }
	// Case des missions : décochée, sauf si l'installeur les a déjà posées ici
	public void Relire() { var j = m.dcs == null ? null : m.Installe(); m.missions = j != null && j.Missions(); }
	async void Chercher() {
		if (m.dcs == null) return; Dire("Recherche de la dernière version…", "", "Installer", false); Boutons(false); string e = null;
		await Task.Run(() => { try { m.Chercher(AppDomain.CurrentDomain.BaseDirectory, source); } catch (Exception x) { e = x.Message; } }); annonce = e; Etat();
	}
	// Ce que la fenêtre propose, d'après ce qui est installé et ce qui est disponible
	public void Etat() {
		var d = Q<TextBlock>("Dossier"); d.Text = m.dcs ?? "introuvable"; d.ToolTip = m.dcs; Barre(0); remplit = true; Q<CheckBox>("Missions").IsChecked = m.missions; remplit = false; Q<Button>("Passer").Visibility = Visibility.Collapsed; sur = false; Q<Button>("Retirer").Content = "Désinstaller";
		if (m.dcs == null) { mode = "dossier"; Dire("DCS n'a pas été trouvé", "Lancez DCS une fois, ou choisissez son dossier dans Parties enregistrées.", "Choisir"); Boutons(false); Q<Button>("Changer").IsEnabled = true; return; }
		var j = m.Installe(); var v = m.dispo;
		if (m.outil != null && !plusTard) { mode = "outil"; Dire("Nouvel installeur disponible", "Version " + Court(m.outil.version) + ", vous avez la " + Court(Moteur.MaVersion) + ". Il se remplace et se relance tout seul, puis propose la mise à jour du mod.", "Mettre à jour"); Boutons(true); Q<Button>("Passer").Visibility = Visibility.Visible; return; }
		if (v == null) { mode = "relire"; Dire(j != null ? "Version " + j.version + " installée" : "Rien à installer pour l'instant", annonce ?? "", "Réessayer"); }
		else {
			double go = v.fichiers.Sum(f => f.taille) / 1e9; string notes = v.notes != null && v.notes.Length > 0 ? string.Join("  ·  ", v.notes.Take(3)) : ""; mode = "installer";
			if (j != null && !j.complet) Dire("Installation à terminer", "La dernière fois, la copie s'est arrêtée en route. Elle reprend où elle en était.", "Reprendre");
			else if (j != null && Moteur.Comparer(v.version, j.version) > 0) Dire("Version " + v.version + " disponible", ("Vous avez la " + j.version + ". " + notes).Trim(), "Mettre à jour");
			else if (j != null && Moteur.Comparer(v.version, j.version) < 0) Dire("Version " + j.version + " installée", "Les paquets à côté de l'installeur sont plus anciens (" + v.version + ").", "Revenir à la " + v.version);
			else if (j != null && j.Missions() != m.missions) Dire("Le mod est à jour", m.missions ? "Les missions d'essai seront ajoutées dans l'éditeur de DCS." : "Les missions d'essai seront retirées, sauf celles que vous avez modifiées.", "Appliquer");
			else if (j != null) Dire("Le mod est à jour", "Version " + j.version + ", installée le " + j.date + ". Si un fichier est abîmé, Réparer le remet.", "Réparer");
			else if (m.ModPresent()) Dire("Version " + v.version + " disponible", "Une copie posée à la main est déjà là : elle sera mise à jour, vos livrées et vos touches sont gardées.", "Mettre à jour");
			else Dire("Version " + v.version + " prête", (notes + string.Format("\nTaille sur le disque : {0:0.0} Go", go)).Trim(), "Installer");
		}
		Boutons(true);
	}
	static string Court(string v) { while (v.EndsWith(".0") && v.Split('.').Length > 2) v = v.Substring(0, v.Length - 2); return v; }
	async void MettreAJourOutil() {
		var x = await Occuper("Mise à jour de l'installeur", m.MettreAJourOutil); if (x == null) try { Process.Start(new ProcessStartInfo(Moteur.Moi, "--apres " + Process.GetCurrentProcess().Id) { UseShellExecute = false }); w.Close(); return; } catch (Exception e) { x = e; }
		plusTard = true; if (x is OperationCanceledException) { Etat(); return; } Souci(x);
	}
	void Choisir() {
		var f = new Microsoft.Win32.OpenFileDialog { Title = "Ouvrez le dossier DCS dans Parties enregistrées, puis validez", InitialDirectory = m.dcs ?? Moteur.PartiesEnregistrees(), CheckFileExists = false, ValidateNames = false, FileName = "Choisir ce dossier", Filter = "Dossier|*.dossier" };
		if (f.ShowDialog(w) != true) return; var d = Path.GetDirectoryName(f.FileName);
		if (!Moteur.EstDcs(d)) { Dire("Ce n'est pas un dossier DCS", "Il doit contenir un dossier Config, par exemple Parties enregistrées\\DCS.", (string)Q<Button>("Agir").Content, Q<Button>("Agir").IsEnabled); return; }
		m.dcs = d; Q<TextBlock>("Dossier").Text = d; Relire(); Chercher();
	}
	void Arreter() { if (stop != null) { stop.Cancel(); Q<Button>("Agir").IsEnabled = false; Q<TextBlock>("Titre").Text = "Arrêt en cours…"; } }
	async Task<Exception> Occuper(string titre, Action a) {
		occupe = true; stop = new CancellationTokenSource(); m.arret = stop.Token; Boutons(false); Barre(0); Dire(titre, "", "Arrêter"); Exception x = null;
		await Task.Run(() => { try { a(); } catch (AggregateException e) { x = e.Flatten().InnerException; } catch (Exception e) { x = e; } }); occupe = false; return x;
	}
	void Souci(Exception x) {
		Etat(); if (x is OperationCanceledException) { Q<TextBlock>("Titre").Text = "Arrêté"; Q<TextBlock>("Detail").Text = "Ce qui est déjà copié est gardé : vous pourrez reprendre."; return; }
		Q<TextBlock>("Titre").Text = "Ça n'a pas marché"; Q<TextBlock>("Detail").Text = x is UnauthorizedAccessException ? "Windows refuse l'écriture dans ce dossier. Fermez DCS et les programmes qui l'utilisent, puis recommencez." : x.Message;
	}
	async void Installer() {
		int n = 0; bool maj = m.Installe() != null; var x = await Occuper(maj ? "Mise à jour en cours" : "Installation en cours", () => n = m.Installer()); if (x != null) { Souci(x); return; }
		Fini(n);
	}
	public void Fini(int n) { Etat(); mode = "fini"; Barre(1); Dire("C'est prêt", (n == 0 ? "Tous les fichiers étaient déjà bons. " : "") + "Lancez DCS : l'avion s'appelle « GlobalEye France ». À plusieurs, chaque joueur doit avoir la version " + m.dispo.version + ".", "Fermer"); }
	async void Retirer() {
		if (!sur) { sur = true; Q<Button>("Retirer").Content = "Oui, désinstaller"; Q<TextBlock>("Titre").Text = "Désinstaller le mod ?"; Q<TextBlock>("Detail").Text = "Seuls les fichiers du GlobalEye sont effacés. Vos touches et vos autres mods restent."; return; }
		System.Collections.Generic.List<string> r = null; var x = await Occuper("Désinstallation", () => r = m.Retirer()); if (x != null) { Souci(x); return; }
		Etat(); Q<TextBlock>("Titre").Text = "Le mod est retiré"; Q<TextBlock>("Detail").Text = r.Count > 0 ? r.Count + " fichier(s) que vous aviez modifiés sont restés en place." : "Il ne reste rien du GlobalEye dans DCS, à part vos réglages de touches.";
	}
	void OuvrirDoc() { try { Process.Start(new ProcessStartInfo(m.Notice()) { UseShellExecute = true }); } catch (Exception e) { Q<TextBlock>("Detail").Text = "La doc ne s'ouvre pas : " + e.Message; } }
	// Image de la fenêtre sans l'afficher (contrôle de l'apparence)
	public void Capture(string f) {
		var c = (FrameworkElement)w.Content; w.Content = null; var g = new Border { Width = 960, Height = 600, Child = c }; System.Windows.Documents.TextElement.SetFontFamily(g, w.FontFamily); System.Windows.Documents.TextElement.SetForeground(g, w.Foreground); g.Resources = w.Resources; TextOptions.SetTextFormattingMode(g, TextFormattingMode.Display);
		g.Measure(new Size(960, 600)); g.Arrange(new Rect(0, 0, 960, 600)); g.UpdateLayout(); var r = new RenderTargetBitmap(1440, 900, 144, 144, PixelFormats.Pbgra32); r.Render(g); var p = new PngBitmapEncoder(); p.Frames.Add(BitmapFrame.Create(r)); using (var s = File.Create(f)) p.Save(s);
	}
	public void Montrer(string vue) {
		if (vue == "cours") { occupe = true; Boutons(false); Dire("Installation en cours", "Copie  ·  842 sur 1 460 Mo", "Arrêter"); Barre(.58); }
		else if (vue == "fini") Fini(3); else if (vue == "retirer") Q<Button>("Retirer").RaiseEvent(new RoutedEventArgs(System.Windows.Controls.Primitives.ButtonBase.ClickEvent)); else if (vue == "sans") { m.dcs = null; Etat(); } else if (vue == "missions") Q<CheckBox>("Missions").IsChecked = true; else if (vue == "outil") { m.outil = new Outil { version = "9.9.0.0" }; Etat(); }
	}
}
public static class Programme {
	// adresse.txt, rangé dans l'exe : première ligne sans « # » ; tant qu'elle n'est pas remplie, seuls les paquets à côté de l'installeur servent
	static string Adresse() { using (var s = new StreamReader(Fenetre.Interne("adresse.txt"))) { var l = s.ReadToEnd().Split('\n').Select(x => x.Trim()).FirstOrDefault(x => x != "" && !x.StartsWith("#")) ?? ""; return l.Contains("A_REMPLACER") ? "" : l; } }
	[System.Runtime.InteropServices.DllImport("kernel32.dll")] static extern bool AttachConsole(int p);
	[STAThread] public static int Main(string[] a) {
		Func<string, string> val = n => { int i = Array.IndexOf(a, n); return i >= 0 && i + 1 < a.Length ? a[i + 1] : null; };
		var m = new Moteur { dcs = val("--dcs") }; string source = val("--source") ?? Adresse(), paquets = val("--paquets") ?? AppDomain.CurrentDomain.BaseDirectory; if (source == "non") source = "";
		bool console = a.Contains("--installer") || a.Contains("--retirer") || a.Contains("--etat") || a.Contains("--outil"), capture = a.Contains("--capture");
		int pid; if (int.TryParse(val("--apres"), out pid)) Moteur.ApresMiseAJour(pid);
		if (!console && !capture) { bool seul; using (new Mutex(true, "GlobalEye_Installeur", out seul)) { if (!seul) return 0; var f = new Fenetre(m, source); f.Vue.Loaded += (s, e) => f.Demarrer(); new Application().Run(f.Vue); return 0; } }
		AttachConsole(-1); try { Console.OutputEncoding = new System.Text.UTF8Encoding(false); } catch { } try {
			if (!a.Contains("--retirer")) try { m.Chercher(paquets, source); } catch (Ennui) { if (!capture) throw; }
			if (capture) { int i = Array.IndexOf(a, "--capture"); var f = new Fenetre(m, source); f.Relire(); f.Etat(); if (a.Length > i + 2) f.Montrer(a[i + 2]); f.Capture(a[i + 1]); return 0; }
			if (a.Contains("--etat")) { var j = m.Installe(); Console.WriteLine("installeur {3}{4} ; disponible {0} ({1}) ; installe {2}", m.dispo.version, m.enLigne ? "en ligne" : "local", j == null ? "rien" : j.version + (j.complet ? "" : " incomplet") + (j.Missions() ? " avec missions" : ""), Moteur.MaVersion, m.outil == null ? "" : ", nouveau " + m.outil.version); }
			if (a.Contains("--outil")) { m.MettreAJourOutil(); Console.WriteLine("installeur remplace"); return 0; }
			if (m.dcs != null) { var j = m.Installe(); m.missions = a.Contains("--missions") || (!a.Contains("--sans-missions") && j != null && j.Missions()); }
			var t = Stopwatch.StartNew();
			if (a.Contains("--installer")) Console.WriteLine("{0} fichier(s) poses en {1:0.0} s", m.Installer(), t.Elapsed.TotalSeconds);
			if (a.Contains("--retirer")) Console.WriteLine("retire ; laisses : [{0}]", string.Join(", ", m.Retirer())); return 0;
		} catch (Exception e) { var x = e is AggregateException ? ((AggregateException)e).Flatten().InnerException : e; Console.WriteLine("ECHEC " + x.GetType().Name + " : " + x.Message); return 1; }
	}
}
