<?php
// Testpilot-widget — includen in behandeling.php wanneer ?testmodus=1
// Verwacht in scope: $user, $csrf, $appointmentId, $appt (met type_name)
// De widget plaatst een uitklapbaar rechterpaneel (desktop-optimized, 320 px)

$tpTesterName   = $user['display_name'] ?? 'Onbekend';
$tpPracticeId   = $user['practice_id']  ?? null;
$tpPracticeName = '';
$tpTreatmentType = htmlspecialchars($appt['type_name'] ?? '', ENT_QUOTES, 'UTF-8');

if ($tpPracticeId) {
    try {
        $stPr = $db->prepare("SELECT name FROM practices WHERE id=? LIMIT 1");
        $stPr->execute([$tpPracticeId]);
        $tpPracticeName = $stPr->fetchColumn() ?: '';
    } catch (Throwable) {}
}

// Nieuwe sessie token aanmaken en opslaan
$tpToken = bin2hex(random_bytes(20));
try {
    $db->prepare("
        INSERT INTO testpilot_sessions
            (token, user_id, tester_name, practice_id, practice_name, treatment_type, appointment_id)
        VALUES (?,?,?,?,?,?,?)
    ")->execute([
        $tpToken,
        (int)$user['id'],
        $tpTesterName,
        $tpPracticeId,
        $tpPracticeName,
        $appt['type_name'] ?? '',
        $appointmentId,
    ]);
} catch (Throwable) {
    $tpToken = 'error';
}
?>
<style>
/* ── Testpilot panel ──────────────────────────────────────────────────── */
#tp-toggle {
  position: fixed; right: 0; top: 50%; transform: translateY(-50%);
  z-index: 1100; background: #1a2e4a; color: #fff;
  border: none; border-radius: 8px 0 0 8px;
  padding: .6rem .5rem; cursor: pointer;
  writing-mode: vertical-rl; text-orientation: mixed;
  font: 700 .72rem/1 'Inter','Segoe UI',system-ui,sans-serif;
  letter-spacing: .08em; text-transform: uppercase;
  display: flex; flex-direction: column; align-items: center; gap: .4rem;
  box-shadow: -2px 0 12px rgba(0,0,0,.18);
  transition: background .15s;
}
#tp-toggle:hover { background: #3aafa9; }
#tp-toggle .tp-dot {
  width: 8px; height: 8px; border-radius: 50%;
  background: #3aafa9; flex-shrink: 0;
}
#tp-toggle .tp-dot.tp-dot-done { background: #22c55e; }

#tp-panel {
  position: fixed; right: -340px; top: 0; width: 340px; height: 100vh;
  background: #fff; z-index: 1099; display: flex; flex-direction: column;
  box-shadow: -4px 0 24px rgba(0,0,0,.14);
  transition: right .25s cubic-bezier(.4,0,.2,1);
  font-family: 'Inter','Segoe UI',system-ui,sans-serif;
  font-size: 14px; color: #1a2e4a;
}
#tp-panel.tp-open { right: 0; }

.tp-header {
  background: #1a2e4a; padding: 1rem 1.1rem .85rem;
  flex-shrink: 0;
}
.tp-header-top {
  display: flex; align-items: center; justify-content: space-between;
  margin-bottom: .6rem;
}
.tp-logo {
  display: flex; align-items: center; gap: .5rem;
}
.tp-logo-mark {
  width: 30px; height: 30px; background: #3aafa9; border-radius: 6px;
  display: flex; align-items: center; justify-content: center;
  font-size: .65rem; font-weight: 800; color: #fff; flex-shrink: 0;
}
.tp-logo-text {
  font-size: .8rem; font-weight: 700; color: #fff; line-height: 1.2;
}
.tp-logo-sub { font-size: .65rem; color: rgba(255,255,255,.5); font-weight: 400; }
.tp-close {
  background: none; border: none; color: rgba(255,255,255,.5);
  cursor: pointer; font-size: 1.1rem; padding: .2rem .3rem; border-radius: 4px;
  transition: color .15s;
}
.tp-close:hover { color: #fff; }

.tp-tester {
  background: rgba(255,255,255,.07); border-radius: 6px;
  padding: .45rem .7rem; font-size: .75rem; color: rgba(255,255,255,.8);
}
.tp-tester strong { color: #fff; display: block; font-size: .8rem; margin-bottom: .1rem; }

.tp-progress-bar {
  display: flex; gap: 3px; padding: .75rem 1.1rem .6rem;
  flex-shrink: 0; border-bottom: 1px solid #e4e9f0;
  background: #f8fafc;
}
.tp-pb-step {
  flex: 1; height: 5px; border-radius: 99px;
  background: #e4e9f0; transition: background .3s;
}
.tp-pb-step.done { background: #22c55e; }
.tp-pb-step.active { background: #3aafa9; }

.tp-body {
  flex: 1; overflow-y: auto; padding: 1.1rem;
}

.tp-step-header {
  display: flex; align-items: center; gap: .5rem;
  margin-bottom: 1rem;
}
.tp-step-num {
  width: 24px; height: 24px; border-radius: 50%;
  background: #3aafa9; color: #fff;
  font-size: .72rem; font-weight: 700;
  display: flex; align-items: center; justify-content: center;
  flex-shrink: 0;
}
.tp-step-title {
  font-size: .9rem; font-weight: 700; color: #1a2e4a;
}
.tp-step-hint {
  font-size: .75rem; color: #64748b; margin-bottom: 1.1rem;
  line-height: 1.5;
}

.tp-question { margin-bottom: 1rem; }
.tp-question label {
  display: block; font-size: .78rem; font-weight: 600;
  color: #374151; margin-bottom: .4rem;
}

/* Sterren */
.tp-stars { display: flex; gap: .25rem; margin-bottom: .3rem; }
.tp-star {
  font-size: 1.4rem; cursor: pointer; transition: transform .1s;
  color: #d1d5db; line-height: 1;
  background: none; border: none; padding: 0;
}
.tp-star:hover, .tp-star.active { color: #f59e0b; transform: scale(1.15); }
.tp-star-label {
  font-size: .7rem; color: #64748b; margin-top: .1rem; min-height: .9rem;
}

/* Tekstveld */
.tp-textarea {
  width: 100%; padding: .5rem .7rem;
  border: 1.5px solid #e2e8f0; border-radius: 7px;
  font-size: .83rem; font-family: inherit; color: #1a2e4a;
  resize: vertical; min-height: 64px;
  transition: border-color .15s;
}
.tp-textarea:focus {
  outline: none; border-color: #3aafa9;
  box-shadow: 0 0 0 3px rgba(58,175,169,.12);
}

/* Probleem toggle */
.tp-problem {
  display: flex; align-items: center; gap: .5rem;
  font-size: .8rem; color: #374151; margin-bottom: 1.1rem;
  cursor: pointer;
}
.tp-problem input[type=checkbox] { accent-color: #dc2626; width: 15px; height: 15px; }
.tp-problem-label { color: #dc2626; font-weight: 600; }

/* Knoppen */
.tp-btn {
  width: 100%; padding: .65rem 1rem;
  border: none; border-radius: 8px;
  font-size: .85rem; font-weight: 700;
  cursor: pointer; font-family: inherit;
  transition: opacity .15s, box-shadow .15s;
}
.tp-btn-primary {
  background: #3aafa9; color: #fff;
}
.tp-btn-primary:hover {
  opacity: .9; box-shadow: 0 2px 8px rgba(58,175,169,.4);
}
.tp-btn-primary:disabled { opacity: .5; cursor: default; }
.tp-btn-secondary {
  background: #f1f5f9; color: #374151; margin-top: .5rem;
}
.tp-btn-secondary:hover { background: #e4e9f0; }
.tp-btn-success {
  background: #16a34a; color: #fff;
}
.tp-btn-success:hover { opacity: .9; }

/* Stap-opgeslagen staat */
.tp-saved-badge {
  display: inline-flex; align-items: center; gap: .35rem;
  background: #dcfce7; color: #166534; border-radius: 99px;
  padding: .25rem .7rem; font-size: .75rem; font-weight: 700;
  margin-bottom: .75rem;
}

/* Eindscherm */
.tp-final-intro {
  background: #e8f5f4; border: 1px solid #3aafa9; border-radius: 8px;
  padding: .75rem .9rem; margin-bottom: 1rem;
  font-size: .8rem; color: #1a2e4a; line-height: 1.5;
}
.tp-final-intro strong { display: block; margin-bottom: .2rem; font-size: .85rem; }

/* Bericht */
.tp-msg {
  padding: .55rem .8rem; border-radius: 7px;
  font-size: .8rem; font-weight: 600; margin-bottom: .75rem;
  display: none;
}
.tp-msg.ok  { background: #dcfce7; border: 1px solid #86efac; color: #166534; display: block; }
.tp-msg.err { background: #fee2e2; border: 1px solid #fca5a5; color: #b91c1c; display: block; }

/* Completed state */
.tp-completed {
  text-align: center; padding: 2rem 1rem;
}
.tp-completed-icon { font-size: 2.5rem; margin-bottom: .75rem; }
.tp-completed h3 { font-size: 1rem; font-weight: 700; margin-bottom: .5rem; }
.tp-completed p { font-size: .82rem; color: #64748b; }
</style>

<!-- Toggle knop (altijd zichtbaar) -->
<button id="tp-toggle" onclick="tpOpen()" title="Testpilot openen">
  <span class="tp-dot" id="tpDot"></span>
  Testpilot
</button>

<!-- Sidebar panel -->
<div id="tp-panel">

  <!-- Header -->
  <div class="tp-header">
    <div class="tp-header-top">
      <div class="tp-logo">
        <div class="tp-logo-mark">TP</div>
        <div class="tp-logo-text">
          Testpilot
          <div class="tp-logo-sub">Celereon — begeleide test</div>
        </div>
      </div>
      <button class="tp-close" onclick="tpClose()" title="Sluiten">✕</button>
    </div>
    <div class="tp-tester">
      <strong><?= htmlspecialchars($tpTesterName) ?></strong>
      <?= $tpPracticeName ? htmlspecialchars($tpPracticeName) . ' · ' : '' ?>
      <?= $tpTreatmentType ?: 'Onbekend behandeltype' ?>
    </div>
  </div>

  <!-- Voortgangsbalk (5 stappen) -->
  <div class="tp-progress-bar" id="tpProgressBar">
    <div class="tp-pb-step active" id="tpPb1"></div>
    <div class="tp-pb-step" id="tpPb2"></div>
    <div class="tp-pb-step" id="tpPb3"></div>
    <div class="tp-pb-step" id="tpPb4"></div>
    <div class="tp-pb-step" id="tpPb5"></div>
  </div>

  <!-- Body (dynamisch gevuld via JS) -->
  <div class="tp-body" id="tpBody">
    <p style="color:#64748b;font-size:.82rem;line-height:1.6;">
      Doorloop de behandeling stap voor stap.<br>
      Het Testpilot-paneel past zich aan op de stap die je open hebt.
    </p>
  </div>

</div>

<script>
(function () {
  const CSRF   = '<?= addslashes($csrf) ?>';
  const TOKEN  = '<?= addslashes($tpToken) ?>';
  const SUBMIT = '/easydent/testpilot_submit.php';

  // ── Stapdefinities ──────────────────────────────────────────────────────
  const STEPS = [
    {
      key: 'intake',
      title: 'Intake & patiëntoverzicht',
      hint: 'Je bekijkt de patiëntgegevens en het dagoverzicht vóór de behandeling.',
      questions: [
        'Is het duidelijk welke patiëntinformatie hier getoond wordt?',
        'Mis je informatie die je als behandelaar nodig hebt?',
      ],
    },
    {
      key: 'treatment',
      title: 'Tandkaart & GOZ-codes',
      hint: 'Je selecteert tanden en registreert de uitgevoerde behandelingen via GOZ-codes.',
      questions: [
        'Is de tandkaart eenvoudig en intuïtief te bedienen?',
        'Zijn de GOZ-codes compleet en herkenbaar voor dit behandeltype?',
      ],
    },
    {
      key: 'summary',
      title: 'Behandeloverzicht',
      hint: 'Je controleert de samenvatting van de geregistreerde behandeling.',
      questions: [
        'Is de samenvatting volledig en begrijpelijk voor de behandelaar?',
        'Klopt de weergave van codes, tanden en bedragen?',
      ],
    },
    {
      key: 'consent',
      title: 'Toestemming & handtekening',
      hint: 'De patiënt geeft digitaal toestemming en zet een handtekening.',
      questions: [
        'Is de toestemmingstekst begrijpelijk voor de patiënt?',
        'Werkt de digitale handtekening prettig op dit apparaat?',
      ],
    },
    {
      key: 'billing',
      title: 'Declaratie & export',
      hint: 'Je exporteert de behandeldata richting Charly.',
      questions: [
        'Is het declaratieoverzicht volledig en correct?',
        'Weet je als behandelaar precies wat je nu moet doen in Charly?',
      ],
    },
  ];

  const STAR_LABELS = ['', 'Slecht', 'Matig', 'Voldoende', 'Goed', 'Uitstekend'];

  // ── State ───────────────────────────────────────────────────────────────
  let currentStep = 1;   // 1-5 (app-stappen)
  let savedSteps  = {};  // { stepNum: true }
  let ratings     = {};  // { stepNum: 1-5 }
  let isCompleted = false;

  // ── Panel open/close ────────────────────────────────────────────────────
  window.tpOpen  = () => document.getElementById('tp-panel').classList.add('tp-open');
  window.tpClose = () => document.getElementById('tp-panel').classList.remove('tp-open');

  // ── Luisteren naar stap-veranderingen vanuit de behandeling-app ─────────
  document.addEventListener('celereon:stepchange', (e) => {
    currentStep = e.detail.step;
    renderStep();
    // Panel openen als er nog niet alle stappen zijn opgeslagen
    if (!isCompleted) tpOpen();
  });

  // ── Voortgangsbalk bijwerken ────────────────────────────────────────────
  function updateProgress() {
    for (let i = 1; i <= 5; i++) {
      const el = document.getElementById('tpPb' + i);
      if (!el) continue;
      el.className = 'tp-pb-step';
      if (savedSteps[i])      el.classList.add('done');
      else if (i === currentStep) el.classList.add('active');
    }
    // Toggle-knop stip
    const dot = document.getElementById('tpDot');
    if (dot) dot.className = 'tp-dot' + (Object.keys(savedSteps).length > 0 ? ' tp-dot-done' : '');
  }

  // ── Ster-widget ─────────────────────────────────────────────────────────
  function renderStars(containerId, stepNum) {
    const c = document.getElementById(containerId);
    if (!c) return;
    const current = ratings[stepNum] || 0;
    c.innerHTML = '';
    for (let s = 1; s <= 5; s++) {
      const btn = document.createElement('button');
      btn.className = 'tp-star' + (s <= current ? ' active' : '');
      btn.textContent = '★';
      btn.title = STAR_LABELS[s];
      btn.onclick = () => {
        ratings[stepNum] = s;
        renderStars(containerId, stepNum);
        const lbl = document.getElementById(containerId + '-lbl');
        if (lbl) lbl.textContent = STAR_LABELS[s];
      };
      c.appendChild(btn);
    }
  }

  // ── Stap renderen ───────────────────────────────────────────────────────
  function renderStep() {
    updateProgress();
    if (isCompleted) { renderCompleted(); return; }

    const idx  = currentStep - 1;
    const step = STEPS[idx];
    if (!step) return;

    const body   = document.getElementById('tpBody');
    const isDone = !!savedSteps[currentStep];

    const savedBadge = isDone
      ? `<div class="tp-saved-badge">✓ Opgeslagen</div>` : '';

    const questionsHtml = step.questions.map((q, qi) => `
      <div class="tp-question">
        <label>${q}</label>
      </div>
    `).join('');

    body.innerHTML = `
      ${savedBadge}
      <div class="tp-step-header">
        <div class="tp-step-num">${currentStep}</div>
        <div class="tp-step-title">${step.title}</div>
      </div>
      <p class="tp-step-hint">${step.hint}</p>

      <div class="tp-question">
        <label>Beoordeling van deze stap</label>
        <div class="tp-stars" id="tpStars${currentStep}"></div>
        <div class="tp-star-label" id="tpStars${currentStep}-lbl">Klik om een beoordeling te geven</div>
      </div>

      <div class="tp-question">
        <label>Opmerkingen (optioneel)</label>
        <textarea class="tp-textarea" id="tpComment${currentStep}" rows="3"
          placeholder="Wat viel je op? Wat werkt goed of niet?">${''}</textarea>
      </div>

      <label class="tp-problem">
        <input type="checkbox" id="tpProblem${currentStep}">
        <span class="tp-problem-label">Probleem gevonden</span>
        <span style="color:#64748b">— iets klopt niet of ontbreekt</span>
      </label>

      <div class="tp-msg" id="tpMsg${currentStep}"></div>

      <button class="tp-btn tp-btn-primary" id="tpSaveBtn${currentStep}"
        onclick="tpSaveStep(${currentStep})">
        ${currentStep < 5 ? 'Opslaan & verder →' : 'Opslaan & afsluiten →'}
      </button>
      ${isDone ? `<button class="tp-btn tp-btn-secondary" onclick="tpClose()">Sluiten</button>` : ''}
    `;

    renderStars('tpStars' + currentStep, currentStep);

    // Herstel eerder ingevulde waarde als al opgeslagen
    if (isDone && ratings[currentStep]) {
      renderStars('tpStars' + currentStep, currentStep);
      const lbl = document.getElementById('tpStars' + currentStep + '-lbl');
      if (lbl) lbl.textContent = STAR_LABELS[ratings[currentStep]];
    }
  }

  // ── Stap opslaan ────────────────────────────────────────────────────────
  window.tpSaveStep = async (stepNum) => {
    const btn     = document.getElementById('tpSaveBtn' + stepNum);
    const msg     = document.getElementById('tpMsg' + stepNum);
    const rating  = ratings[stepNum] || null;
    const comment = (document.getElementById('tpComment' + stepNum)?.value || '').trim();
    const problem = document.getElementById('tpProblem' + stepNum)?.checked ? 1 : 0;

    if (btn) { btn.disabled = true; btn.textContent = 'Opslaan…'; }

    const fd = new FormData();
    fd.append('csrf_token', CSRF);
    fd.append('token',      TOKEN);
    fd.append('action',     'step');
    fd.append('step_num',   stepNum);
    fd.append('step_key',   STEPS[stepNum - 1].key);
    if (rating)  fd.append('rating',  rating);
    if (comment) fd.append('comment', comment);
    fd.append('has_problem', problem);

    try {
      const res  = await fetch(SUBMIT, { method: 'POST', body: fd });
      const data = await res.json();
      if (data.ok) {
        savedSteps[stepNum] = true;
        // Na stap 5 → eindscherm tonen
        if (stepNum === 5) {
          currentStep = 6;
          renderFinal();
        } else {
          renderStep();
        }
        updateProgress();
      } else {
        if (msg) { msg.textContent = data.error || 'Opslaan mislukt.'; msg.className = 'tp-msg err'; }
        if (btn) { btn.disabled = false; btn.textContent = 'Opslaan & verder →'; }
      }
    } catch {
      if (msg) { msg.textContent = 'Verbindingsfout.'; msg.className = 'tp-msg err'; }
      if (btn) { btn.disabled = false; btn.textContent = 'Opslaan & verder →'; }
    }
  };

  // ── Eindscherm ──────────────────────────────────────────────────────────
  function renderFinal() {
    const body = document.getElementById('tpBody');
    body.innerHTML = `
      <div class="tp-final-intro">
        <strong>Alle stappen beoordeeld!</strong>
        Geef tot slot een totaalbeoordeling en vul in wat je het meest opviel.
      </div>

      <div class="tp-question">
        <label>Totaalbeoordeling van de workflow</label>
        <div class="tp-stars" id="tpStarsFinal"></div>
        <div class="tp-star-label" id="tpStarsFinal-lbl">Klik om een beoordeling te geven</div>
      </div>

      <div class="tp-question">
        <label>Wat moet absoluut anders?</label>
        <textarea class="tp-textarea" id="tpImprove" rows="3"
          placeholder="Wat werkte niet goed of ontbrak?"></textarea>
      </div>

      <div class="tp-question">
        <label>Wat werkt goed?</label>
        <textarea class="tp-textarea" id="tpWorksWell" rows="3"
          placeholder="Wat vond je prettig of overzichtelijk?"></textarea>
      </div>

      <div class="tp-msg" id="tpMsgFinal"></div>

      <button class="tp-btn tp-btn-success" onclick="tpSubmitFinal()">
        ✓ Testpilot afronden
      </button>
    `;
    renderStars('tpStarsFinal', 'final');
  }

  // ── Eindscherm opslaan ──────────────────────────────────────────────────
  window.tpSubmitFinal = async () => {
    const rating    = ratings['final'] || null;
    const improve   = (document.getElementById('tpImprove')?.value   || '').trim();
    const worksWell = (document.getElementById('tpWorksWell')?.value  || '').trim();

    const fd = new FormData();
    fd.append('csrf_token', CSRF);
    fd.append('token',      TOKEN);
    fd.append('action',     'final');
    if (rating)    fd.append('overall_rating',  rating);
    if (improve)   fd.append('improve_text',    improve);
    if (worksWell) fd.append('works_well_text', worksWell);

    try {
      const res  = await fetch(SUBMIT, { method: 'POST', body: fd });
      const data = await res.json();
      if (data.ok) {
        isCompleted = true;
        renderCompleted();
      } else {
        const msg = document.getElementById('tpMsgFinal');
        if (msg) { msg.textContent = data.error || 'Opslaan mislukt.'; msg.className = 'tp-msg err'; }
      }
    } catch {
      const msg = document.getElementById('tpMsgFinal');
      if (msg) { msg.textContent = 'Verbindingsfout.'; msg.className = 'tp-msg err'; }
    }
  };

  // ── Afgerond scherm ─────────────────────────────────────────────────────
  function renderCompleted() {
    const body = document.getElementById('tpBody');
    body.innerHTML = `
      <div class="tp-completed">
        <div class="tp-completed-icon">✅</div>
        <h3>Testpilot afgerond</h3>
        <p>Bedankt voor je feedback!<br>
        De resultaten zijn opgeslagen en zichtbaar in het admin-scherm.</p>
        <button class="tp-btn tp-btn-secondary" style="margin-top:1.5rem" onclick="tpClose()">
          Sluiten
        </button>
      </div>
    `;
    const dot = document.getElementById('tpDot');
    if (dot) { dot.className = 'tp-dot tp-dot-done'; dot.style.background = '#22c55e'; }
  }

  // ── Init: eerste stap tonen ─────────────────────────────────────────────
  renderStep();

})();
</script>
