# Design and Optimization of a 2D Pixel Art Narrative Detective Game with Psychological-State Deduction Synthesis

Harri Supriadi¹, Maula Mirza Ananda¹, Muhiban Fadlan Nursaid¹, Zahran Zaidan Saputra¹, Zharfan Faza Wibawa¹\*, Rasim¹  
¹Department of Computer Science, Faculty of Mathematics and Natural Sciences Education, Universitas Pendidikan Indonesia  
Jl. Dr. Setiabudhi No. 229, Bandung 40154, Indonesia  
\*Corresponding author: `zharfanfw@upi.edu`

---

**Abstract—** Narrative-driven detective games must balance meaningful player agency, transparent deductive reasoning, and compact multimedia asset distribution. Many existing mystery games either rely on linear dialogue trees or permit unrestricted trial-and-error item combinations that weaken logical tension, while uncompressed high-resolution cutscenes and audio inflate storage footprints. This study presents the design, implementation, and optimization of *The Lethe Protocol: Concord 2084*, a 2D pixel art detective adventure game built on Godot Engine 4.7.2. The system integrates a data-driven JSON narrative across a prologue and five chapters with 23 branching choice points, two hidden psychological meters (Memory and Suspicion) driving five distinct endings, and a six-health-point evidence synthesis mechanic (*ItemCombiner*) paired with per-chapter *Core Gate* validation to prevent brute-force guessing. Visual and interactive feedback are reinforced through 2D affine transformations, dynamic lighting, particle effects, custom GLSL shaders (*CRT scanline* and *memory glitch*), and five classical animation principles. To minimize distribution size, a hybrid multimedia pipeline applies LANCZOS downscaling (`2752x1536` to `1280x720`), progressive JPEG encoding, 256-color palette quantization with Floyd-Steinberg dithering for PNG, and Ogg Vorbis 44.1 kHz psychoacoustic audio compression. Empirical evaluation across seven headless automated test scripts confirms zero runtime errors and full reachability of all five endings. Storage measurements across 40 primary multimedia files demonstrate a total reduction from `83,586.9 KB` (`81.63 MiB`) to `13,766.8 KB` (`13.44 MiB`), achieving an overall **83.5%** space savings (**93.5%** on cutscenes) without degrading visual clarity on a `640x360` nearest-filtered virtual canvas.

**Keywords—** *Narrative detective game, Pixel art, Deduction synthesis, GLSL shaders, Multimedia compression*

---

## I. Introduction

Interactive narrative games increasingly rely on player choices to shape emotional engagement and perceived agency [1]. However, designing detective and mystery games introduces a distinct tension: players expect freedom to investigate, yet unrestricted trial-and-error interactions can trivialize deductive reasoning, while overly explicit morality bars can undermine immersion. Prior studies demonstrate that implicit consequence tracking fosters sustained emotional association without the immediate anxiety or determinism of explicit scoreboards [2], and that visible morality tracking menus can constrain narrative agency by reducing complex ethical deliberation into obvious binary choices [3].

To encourage genuine logical inference rather than reflex or guessing, detective games benefit from convergent thinking structures in which players gather clues, identify causal links, and synthesize conclusions [4]. Designing fair problem spaces also requires graduated hinting and world consistency so players can reason through clues without arbitrary dead ends or explicit spoilers [5]. Beyond mechanics, narrative games serve as effective vehicles for cultural heritage education and social commentary—particularly when they combine information capsules, task-driven exploration [6], and themes of indigenous land rights [7].

From a technical standpoint, delivering an atmospheric 2D pixel art detective experience requires cohesive computer graphics, responsive animation, and efficient multimedia storage. Real-time 2D dynamic lighting implemented via GLSL shaders adds visual depth with minimal frame-rate overhead [8]. Similarly, adapting classical animation principles—such as *staging* and brief *anticipation*—ensures character actions remain expressive without sacrificing input responsiveness [9], while adherence to *pixel art grammar* preserves readability across low-resolution canvases [10]. At the asset level, combining lossy Discrete Cosine Transform (DCT) JPEG compression for gradient-rich illustrations with lossless DEFLATE PNG and edge-aware color quantization preserves visual fidelity [11], [12], while Ogg Vorbis retains high spectral fidelity compared to competing lossy audio codecs at equivalent bitrates [13].

Despite extensive research on each discipline individually, few documented implementations unify branching narrative constraints, 2D shader-driven graphics, classical animation principles, and quantified hybrid multimedia compression within a single lightweight engine pipeline. Therefore, this paper presents *The Lethe Protocol: Concord 2084*, addressing two objectives: (1) designing an integrated detective game architecture with hidden psychological tracking and bounded evidence synthesis (*6 HP Core Gate*), and (2) evaluating its functional correctness and storage efficiency across compressed visual and audio assets.

---

## II. Research Methodology

### A. Research Design and Procedures

The game was developed using **Godot Engine 4.7.2** following a modular *scene-driven* and *data-driven* architecture on a `640x360` 16:9 virtual canvas (`1280x720` window override, `canvas_items` stretch mode, and `nearest` texture filtering). Global state is managed by five *Autoload Singletons* (`GameManager`, `SaveManager`, `UIManager`, `AudioManager`, and `SettingsManager`), while chapter-specific logic inherits from a shared `ChapterController` base class (`chapter_base.gd`).

1. **Narrative and Deduction System:** Dialogue content (`chapter_1..5_dialogue.json`, 20 primary entries and 23 choice points) and forensic evidence (`evidence_database.json`, 20 raw items and 7 synthesis recipes) are decoupled from GDScript logic. Choices adjust two hidden variables—`memory_meter` (truth recovery) and `suspicion_meter` (bureaucratic scrutiny)—evaluated sequentially by `GameManager.determine_automatic_ending()`. To prevent brute-force item pairing, the `ItemCombiner` interface (`[C]`) enforces a 6-HP integrity budget (`max_hp = 60`, `-10` penalty per invalid pair) and triggers a *Game Over* state upon depletion. Each chapter requires one mandatory deduction (*Core Gate*: `EVID-COMB-102`, `202`, `302`, `401`) before `ExitTrigger` unlocks progression, while optional combinations award up to `+53%` bonus memory.

![ItemCombiner 6-HP Synthesis Interface](screenshots/04_item_combiner.png)  
*Figure 1. Evidence synthesis interface (`ItemCombiner`) showing thematic clue pairing and the 6-HP integrity bar.*

2. **2D Graphics and Animation Pipeline:** Object transformations cover 4-directional player translation (`player.gd`), linear-interpolated drone patrols (`ScannerDrone`), continuous procedural vector rotation (`rotating_prop.gd`), and UI/scanner ring scaling (`0.3` to `1.45`). Atmosphere is rendered via `CanvasModulate` + `PointLight2D`, `CPUParticles2D` (*acid rain*, *phosphor ash*, *undercity sparks*), and two custom GLSL shaders: `crt_scanline.gdshader` (sinusoidal scanlines and radial vignette) and `memory_glitch.gdshader` (`hint_screen_texture` horizontal band tearing and RGB chromatic aberration triggered on `memory_flashback`). Five animation principles—*Squash & Stretch*, *Anticipation* (`0.06s` compression prior to `play_action_scan()`), *Follow Through* (`Tween.TRANS_BACK`), *Timing* (`0.34s` step interval, `0.025s/char` typewriter), and *Ease In/Out*—are implemented via `AnimatedSprite2D` and `Tween` curves.

3. **Multimedia Compression Pipeline:** Twenty-four `.jpg` cutscene slides were downscaled from `2752x1536` to `1280x720` using `LANCZOS` resampling and encoded as Progressive JPEG (`quality = 85`, metadata stripped). One `.png` asset (`chapter3-slide1.png`) was downscaled (`1672x941` to `1280x720`), quantized to 256 colors (`FASTOCTREE` with Floyd-Steinberg dithering), and compressed via lossless DEFLATE. Raw audio assets were encoded into **Ogg Vorbis 44.1 kHz** (`libvorbis`) at `112 kbps` stereo for background music (BGM) and `80 kbps` mono with silence trimming for sound effects (SFX), supported by a CLI automation script (`tools/compress_assets.sh`).

### B. Evaluation Method

Functional verification was conducted using seven automated *headless* Godot test scripts (`godot/tests/`): `smoke_test.gd`, `test_interaction.gd`, `test_chapter1_extended.gd`, `test_ch1_to_ch2.gd`, `test_ch2_colin_cutscene.gd`, `test_ch2_to_ch3.gd`, and `test_ch4_ch5.gd`. These scripts validate scene instantiation, JSON save/load persistence across three slots, Core Gate blocking, 5-digit `DialLockUI` (`1-2-0-9-4`), delayed evidence spawning in Chapter 2, and reachability of all five endings (`exit code 0`). Multimedia efficiency was evaluated by comparing exact pre- and post-optimization file sizes (KB/MiB) and computing percentage storage reduction.

---

## III. Results and Discussion

### A. Results

Table I summarizes the verified resolution conditions and automated test outcomes for the five narrative endings evaluated by `GameManager.determine_automatic_ending()`.

**Table I. Automatic Five-Ending Resolution Rules and Automated Verification**

| Ending ID | Title | Condition (`GameManager.gd`) | Verification Status |
| :---: | :--- | :--- | :---: |
| **Ending 4** | *Dihapus & Direkondisi Permanen* | `suspicion_meter >= 75` (Ch.4 ambush / Ch.5) | Pass (`test_ch4_ch5`) |
| **Ending 5** | *Alat yang Patuh* | `suspicion < 75` and `memory_meter < 50` | Pass (`test_ch4_ch5`) |
| **Ending 2** | *Kesepian Sang Pemimpin Bayangan* | `memory >= 70` and `suspicion < 40` | Pass (`test_ch4_ch5`) |
| **Ending 1** | *Pengorbanan yang Membakar Kota* | `memory >= 70` and `40 <= suspicion < 75` | Pass (`test_ch4_ch5`) |
| **Ending 3** | *Membunuh Ayah untuk Kedua Kalinya* | `50 <= memory < 70` and `suspicion < 75` | Pass (`test_ch4_ch5`) |

All seven headless test scripts completed with exit code `0` and zero node/resource leaks. Figure 2 illustrates the runtime output of `memory_glitch.gdshader` combined with `PointLight2D` lighting and procedural fan rotation in the Sub-Sector 4 warehouse.

![Memory Glitch Shader and 2D Lighting](screenshots/07_memory_glitch.png)  
*Figure 2. Runtime output of `memory_glitch.gdshader` (horizontal band tearing and RGB shift) layered over `PointLight2D` warehouse lighting.*

Table II presents the measured storage reduction across the 40 primary benchmarked multimedia files (25 cutscenes and 15 initial audio tracks). In the final release build, two additional `.ogg` tracks (`bgm_chapter1_2.ogg` at `1,275.0 KB` and `sfx_walk.ogg` at `7.2 KB`) were integrated, bringing the active audio repository to 17 `.ogg` files totaling `11,596.5 KB` (`11.32 MiB`).

**Table II. Multimedia Asset Compression Efficiency (40 Measured Benchmark Files)**

| Asset Category | File Count | Optimization Method | Initial Size | Final Size | Reduction |
| :--- | :---: | :--- | ---: | ---: | :---: |
| Cutscene JPG | 24 | `LANCZOS` `1280x720`, Progressive JPEG Q=85 | 51,213.3 KB | 3,194.6 KB | 93.8% |
| Cutscene PNG | 1 | `LANCZOS` `1280x720`, 256-color `FASTOCTREE` + DEFLATE | 2,040.7 KB | 257.9 KB | 87.4% |
| BGM (Initial Set) | 4 | Ogg Vorbis 44.1 kHz Stereo, 112 kbps | 27,484.4 KB | 10,181.7 KB | 63.0% |
| SFX (Initial Set) | 11 | Silence trim + Ogg Vorbis 44.1 kHz Mono, 80 kbps | 2,848.6 KB | 132.7 KB | 95.3% |
| **Total** | **40** | **Combined Image + Audio Pipeline** | **83,586.9 KB** | **13,766.8 KB** | **83.5%** |

### B. Discussion

Hiding `memory_meter` and `suspicion_meter` during gameplay aligns with findings by Wang [2] and Joyce [3]: rather than reducing moral choices to transparent point-farming, implicit tracking preserves suspense and encourages players to weigh dialogue consequences empathetically. Pairing thematic clue descriptions with a 6-HP synthesis limit operationalizes convergent thinking [4] and puzzle fairness [5], preventing brute-force guessing without causing unrecoverable soft-locks.

On the graphics and animation side, isolating pixel art rendering to a `640x360` `nearest`-filtered viewport while applying GLSL post-processing (`memory_glitch.gdshader`, `crt_scanline.gdshader`) and `PointLight2D` preserves crisp sprite silhouettes [10] while achieving atmospheric depth comparable to prior 2D GLSL lighting studies [8]. For multimedia storage, separating gradient-rich cutscenes (lossy Progressive JPEG, `-93.8%`) from sharp UI/cutscene plates (quantized PNG, `-87.4%`) and encoding audio in Ogg Vorbis (`-66.0%` on the initial audio set) confirms the practical trade-offs reported in image and audio codec literature [11]–[13], yielding an **83.5%** total reduction (`81.63 MiB` down to `13.44 MiB`).

### C. Limitations

This study has three primary limitations. First, evaluation focused on deterministic automated functional testing and byte-level storage metrics rather than a large-scale human player survey or formal PSNR/SSIM perceptual scoring. Second, local save slots (`user://saves/slot_*.json`) are stored as unencrypted JSON to aid debugging, which is suitable for an offline prototype but not tamper-resistant for competitive distribution. Third, dialogue and evidence triggers rely on matching string identifiers across JSON and scene files, requiring strict regression testing whenever new content is added.

---

## IV. Conclusion

*The Lethe Protocol: Concord 2084* demonstrates that branching narrative constraints, 2D GLSL shaders and lighting, classical animation principles, and hybrid multimedia compression can be unified cleanly within Godot Engine 4.7.2. Automated headless verification confirms that all five endings, Core Gate synthesis locks, and puzzle mechanics execute without leaks or deadlocks, while the multimedia pipeline achieves a **93.5%** size reduction across 25 cutscenes and **83.5%** overall savings across the 40 benchmarked assets. Future work should conduct structured playtesting with target audiences to empirically measure player perception of the 6-HP deduction mechanic and cultural heritage engagement, alongside adding lightweight save-file integrity checks.

---

## Acknowledgments

The authors thank Dr. Rasim, M.T., for guidance throughout the integrated Capstone Project at the Department of Computer Science, Universitas Pendidikan Indonesia.

---

## References

[1] S. Wright and A. Denisova, “‘It’s a terrible choice to make but also a necessary one’: Exploring player experiences with moral decision making mechanics in video games,” *Comput. Human Behav.*, 2024, doi: 10.1016/j.chb.2024.108424.  
[2] Y. Wang, “How interactive choice design influences player emotion and decision behavior in narrative-driven games,” in *Proc. Int. Conf. Image, Algorithms, and Artificial Intelligence (ICIAAI)*, 2026, doi: 10.4108/eai.22-5-2026.2365156.  
[3] L. Joyce, “Agency in meaning and intent: Limitations of morality systems in interactive narrative games,” *BRILL eBooks*, 2016, doi: 10.1163/9781848883390_009.  
[4] F. N. Işık, E. Karakoç, and F. Demiray, “Mind-focused interaction: A convergent thinking approach in a story-based detective game,” *Düzce Üniversitesi Bilim ve Teknoloji Dergisi*, 2025, doi: 10.29130/dubited.1694468.  
[5] H. A. Spies, “Puzzle, world, trust: Interactive fiction heuristics for lesson design,” in *Proc. Eur. Conf. Games Based Learning (ECGBL)*, 2026, doi: 10.34190/ecgbl.20.2.5404.  
[6] D. Camuñas García, M. P. Cáceres Reche, M. d. l. E. Cambil Hernández, and M. E. Lorenzo-Martín, “Digital game-based heritage education: Analyzing the potential of heritage-based video games,” *Educ. Sci.*, 2024, doi: 10.3390/educsci14040396.  
[7] E. LaPensée, “When Rivers Were Trails: Cultural expression in an indigenous video game,” *Int. J. Heritage Stud.*, 2020, doi: 10.1080/13527258.2020.1746919.  
[8] M. D. Robinsyah, E. M. A. Jonemaro, and T. Afirianto, “Implementasi real-time dynamics lighting dan soft shadow pada lingkungan game 2-dimensi (studi kasus game Wipe-It-Off),” *J. Pengembangan Teknologi dan Ilmu Komputer*, 2018.  
[9] J. Cooper, “The 12 animation principles,” in *Game Anim: Video Game Animation Explained*, A K Peters/CRC Press, 2019, doi: 10.1201/b22299-3.  
[10] A. M. Osadcha and D. Dobrovolskyi, “Artistic and stylistic principles of pixel art in computer game design,” *Demiurge Ideas Technol. Perspect. Des.*, 2025, doi: 10.31866/2617-7951.8.2.2025.347540.  
[11] N. Mobeen, A. Channappa, and S. B., “Image compression methods for efficient storage and transmission,” *World J. Adv. Res. Rev.*, 2021, doi: 10.30574/wjarr.2021.11.1.0172.  
[12] H. Huang, K. Xu, R. R. Martin, F. Huang, and S.-M. Hu, “Efficient, edge-aware, combined color quantization and dithering,” *IEEE Trans. Image Process.*, 2015, doi: 10.1109/tip.2015.2513599.  
[13] A. Król and T. Szymczyk, “Comparative analysis of the quality of recorded sound in the function of different recording formats,” *J. Comput. Sci. Inst.*, 2022, doi: 10.35784/jcsi.2934.
