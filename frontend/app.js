document.addEventListener('DOMContentLoaded', () => {
  const form = document.getElementById('demoForm');
  const result = document.getElementById('result');
  const openDemo = document.getElementById('openDemo');
  const openHelp = document.getElementById('openHelp');
  const clear = document.getElementById('clear');

  // UI helpers: toast + modal
  const toastRoot = document.getElementById('toast');
  function showToast(msg, type = 'info', ms = 3500) {
    const item = document.createElement('div');
    item.className = `item ${type}`;
    item.textContent = msg;
    toastRoot.appendChild(item);
    // force reflow for animation
    requestAnimationFrame(() => item.classList.add('show'));
    setTimeout(() => { item.classList.remove('show'); setTimeout(() => item.remove(), 280); }, ms);
  }

  // Modal controls
  const loginModal = document.getElementById('loginModal');
  const modalUser = document.getElementById('modalUser');
  const modalPass = document.getElementById('modalPass');
  const modalLogin = document.getElementById('modalLogin');
  const modalCancel = document.getElementById('modalCancel');
  const modalClose = document.getElementById('modalClose');
  function showModal() { loginModal.setAttribute('aria-hidden', 'false'); modalUser.focus(); }
  function hideModal() { loginModal.setAttribute('aria-hidden', 'true'); }
  modalCancel.addEventListener('click', hideModal); modalClose.addEventListener('click', hideModal);

  // top actions area (login button will live here)
  const topActions = document.querySelector('.topbar .actions') || document.getElementById('topActions');
  const loginBtn = document.createElement('button'); loginBtn.className = 'btn'; loginBtn.textContent = 'Iniciar sesión';
  topActions.appendChild(loginBtn);

  let token = null; let username = null;

  // Tasks section is now in HTML, just get references and animate
  const tasksArea = document.getElementById('tasks');
  if (tasksArea) {
    setTimeout(() => {
      tasksArea.style.transition = 'all 0.6s cubic-bezier(0.25, 0.46, 0.45, 0.94)';
      tasksArea.style.opacity = '1';
      tasksArea.style.transform = 'translateY(0)';
    }, 300);
  }
  
  // Add focus animation to task input
  const taskInput = document.getElementById('taskText');
  if (taskInput) {
    taskInput.addEventListener('focus', function() {
      this.style.borderColor = '#2b6df6';
      this.style.boxShadow = '0 0 0 4px rgba(43, 109, 246, 0.1)';
      this.style.transform = 'scale(1.02)';
    });
    
    taskInput.addEventListener('blur', function() {
      this.style.borderColor = '#e5e7eb';
      this.style.boxShadow = '';
      this.style.transform = 'scale(1)';
    });
  }

  // Smooth scroll with animation
  openDemo.addEventListener('click', () => {
    const demoSection = document.getElementById('demo');
    demoSection.scrollIntoView({ behavior: 'smooth', block: 'start' });
    setTimeout(() => {
      document.getElementById('name').focus();
      demoSection.style.animation = 'pulse 0.6s ease';
      setTimeout(() => demoSection.style.animation = '', 600);
    }, 500);
  });
  
  openHelp.addEventListener('click', () => {
    showToast('💡 Abre index.html con doble clic. Rellena el formulario y pulsa Enviar.', 'info', 3000);
    openHelp.style.transform = 'scale(0.95)';
    setTimeout(() => openHelp.style.transform = '', 150);
  });
  
  clear.addEventListener('click', () => {
    form.reset();
    result.style.animation = 'fadeIn 0.4s ease';
    result.textContent = '';
    showToast('✨ Formulario limpiado', 'success', 1500);
    clear.style.transform = 'rotate(180deg)';
    setTimeout(() => clear.style.transform = '', 300);
  });

  // API base: detect automatically which backend is available
  let API_BASE = '';
  let detectedPort = null;
  
  // Helper function to create timeout promise
  function timeoutPromise(ms) {
    return new Promise((_, reject) => {
      setTimeout(() => reject(new Error('Timeout')), ms);
    });
  }
  
  // Try to detect which backend is running
  (async function detectBackend() {
    const ports = [7071, 8001]; // Python backend, Node.js shim
    for (const port of ports) {
      try {
        const response = await Promise.race([
          fetch(`http://localhost:${port}/api/health`, { method: 'GET' }),
          timeoutPromise(1000)
        ]);
        if (response && response.ok) {
          detectedPort = port;
          API_BASE = `http://localhost:${port}`;
          console.log(`Backend detectado en puerto ${port}`);
          break;
        }
      } catch (e) {
        // Continue to next port
      }
    }
  })();
  
  async function api(path, opts = {}) {
    const headers = Object.assign({}, opts.headers || {});
    if (token) headers['Authorization'] = 'Bearer ' + token;
    
    // Try detected port first, then fallback to both ports
    const portsToTry = detectedPort ? [detectedPort, 7071, 8001] : [7071, 8001];
    
    for (const port of portsToTry) {
      try {
        const url = `http://localhost:${port}/api/${path}`;
        const r = await Promise.race([
          fetch(url, Object.assign({}, opts, { headers })),
          timeoutPromise(5000)
        ]);
        if (r.ok || r.status !== 0) {
          // Update detected port if successful
          if (!detectedPort || detectedPort !== port) {
            detectedPort = port;
            API_BASE = `http://localhost:${port}`;
          }
          return r;
        }
      } catch (e) {
        // Try next port
        if (port === portsToTry[portsToTry.length - 1]) {
          throw new Error(`No se pudo conectar al backend en ningún puerto. Asegúrate de ejecutar .\\start.ps1`);
        }
      }
    }
  }

  // quick health check to help the user diagnose connection problems
  (async function checkBackend() {
    // Wait a bit for backend detection
    await new Promise(resolve => setTimeout(resolve, 1500));
    
    const ports = [7071, 8001];
    let connected = false;
    
    for (const port of ports) {
      try {
        const r = await Promise.race([
          fetch(`http://localhost:${port}/api/health`, { method: 'GET' }),
          timeoutPromise(2000)
        ]);
        if (r && r.ok) {
          const data = await r.json();
          const serviceName = data.service || 'Backend';
          showToast(`✅ ${serviceName} conectado (puerto ${port})`, 'success', 3000);
          detectedPort = port;
          API_BASE = `http://localhost:${port}`;
          connected = true;
          return;
        }
      } catch (e) {
        // Try next port
      }
    }
    
    if (!connected) {
      showToast('⚠️ No se pudo conectar al backend. Ejecuta .\\start.ps1 para iniciar los servicios', 'error', 8000);
    }
  })();

  // Login flow using modal
  loginBtn.addEventListener('click', () => { showModal(); });
  modalLogin.addEventListener('click', async () => {
    const user = (modalUser.value || 'demo').trim(); const pass = (modalPass.value || 'demo');
    modalLogin.disabled = true;
    try {
      const r = await fetch((API_BASE ? API_BASE : '') + '/api/login', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ username: user, password: pass }) });
      if (!r.ok) throw new Error('Credenciales incorrectas o servidor inaccesible');
      const j = await r.json(); token = j.token; username = user; loginBtn.textContent = username; showToast('✓ Login correcto', 'success'); hideModal(); loadTasks(); loadCourses(); loadStats();
    } catch (err) { console.error(err); showToast('✗ Error login: ' + (err.message || err), 'error', 4000); }
    finally { modalLogin.disabled = false; }
  });

  // add task with animation
  const addTaskBtn = document.getElementById('addTask');
  const taskTextInput = document.getElementById('taskText');
  
  addTaskBtn.addEventListener('click', async () => {
    const text = (taskTextInput.value || '').trim();
    if (!text) {
      showToast('✏️ Escribe una tarea primero', 'error', 2000);
      taskTextInput.style.animation = 'pulse 0.5s ease';
      taskTextInput.focus();
      setTimeout(() => taskTextInput.style.animation = '', 500);
      return;
    }
    
    addTaskBtn.disabled = true;
    addTaskBtn.style.transform = 'scale(0.95)';
    
    try {
      const r = await api('tasks', {
        method: 'POST',
        headers: { 
          'Content-Type': 'application/json',
          'x-user-id': username || 'default'
        },
        body: JSON.stringify({ text, done: false })
      });
      
      if (!r.ok) throw new Error('No se pudo crear la tarea');
      
      taskTextInput.value = '';
      showToast('✨ Tarea creada exitosamente', 'success', 2000);
      
      // Animate button
      addTaskBtn.style.transform = 'scale(1.1)';
      setTimeout(() => {
        addTaskBtn.style.transform = '';
        loadTasks();
        loadStats(); // Update stats
      }, 200);
    } catch (e) {
      console.error(e);
      showToast('❌ Error al crear la tarea', 'error', 3000);
      addTaskBtn.style.transform = '';
    } finally {
      addTaskBtn.disabled = false;
    }
  });
  
  // Enter key to add task
  taskTextInput.addEventListener('keypress', (e) => {
    if (e.key === 'Enter') {
      addTaskBtn.click();
    }
  });

  document.getElementById('syncTeams').addEventListener('click', async () => {
    const syncBtn = document.getElementById('syncTeams');
    syncBtn.disabled = true;
    syncBtn.innerHTML = '⏳ Sincronizando...';
    syncBtn.style.transform = 'rotate(360deg)';
    syncBtn.style.transition = 'transform 1s ease';
    
    try {
      const r = await api('teams_sync', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ user: username || 'demo' })
      });
      const j = await r.json();
      showToast('🔄 ' + (j.message || 'Sincronización completada'), 'success', 3000);
    } catch (e) {
      console.error(e);
      showToast('❌ Error en la sincronización', 'error', 3000);
    } finally {
      setTimeout(() => {
        syncBtn.disabled = false;
        syncBtn.innerHTML = '🔄 Sync Teams';
        syncBtn.style.transform = '';
      }, 1000);
    }
  });

  async function loadTasks() {
    const list = document.getElementById('tasksList');
    if (!list) return;
    
    list.innerHTML = '<div class="tasks-empty">Cargando...</div>';
    try {
      const r = await api('tasks', {
        headers: { 'x-user-id': username || 'default' }
      });
      if (!r.ok) {
        list.innerHTML = '<div class="tasks-empty">✗ No se pudo cargar tareas</div>';
        return;
      }
      const j = await r.json();
      const tasks = (j.data?.tasks || j.tasks || []);
      if (!tasks.length) {
        list.innerHTML = '<div class="tasks-empty">📝 Aún no tienes tareas</div>';
        return;
      }
      list.innerHTML = '';
      tasks.forEach((t, index) => {
        const el = document.createElement('div');
        el.className = 'task';
        el.style.opacity = '0';
        el.style.transform = 'translateX(-20px)';
        el.innerHTML = `
          <div style="display:flex;align-items:center;gap:12px">
            <div class="text">${escapeHtml(t.text || t.name || 'Tarea')}</div>
            <div class="meta">${t.id ? 'id:' + escapeHtml(t.id) : ''}</div>
          </div>
          <div class="actions">
            <button class="btn small danger" data-id="${t.id}" data-action="del">🗑️ Borrar</button>
          </div>
        `;
        list.appendChild(el);
        
        // Stagger animation
        setTimeout(() => {
          el.style.transition = 'all 0.4s cubic-bezier(0.25, 0.46, 0.45, 0.94)';
          el.style.opacity = '1';
          el.style.transform = 'translateX(0)';
        }, index * 100);
        
        const deleteBtn = el.querySelector('[data-action="del"]');
        deleteBtn.addEventListener('click', async (ev) => {
          const id = ev.target.getAttribute('data-id');
          const taskEl = ev.target.closest('.task');
          
          // Animate deletion
          taskEl.style.transform = 'translateX(100%)';
          taskEl.style.opacity = '0';
          
          try {
            await api('tasks?' + new URLSearchParams({ id }).toString(), { 
              method: 'DELETE',
              headers: { 'x-user-id': username || 'default' }
            });
            showToast('🗑️ Tarea eliminada', 'success', 2000);
            setTimeout(() => {
              loadTasks();
              loadStats(); // Update stats
            }, 300);
          } catch (e) {
            console.error(e);
            showToast('❌ Error eliminando tarea', 'error', 3000);
            taskEl.style.transform = '';
            taskEl.style.opacity = '1';
          }
        });
      });
    } catch (e) { console.error(e); list.innerHTML = '<div class="tasks-empty">⚠ API no disponible</div>'; showToast('No se puede conectar al backend', 'error', 3000); }
  }

  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const name = document.getElementById('name').value.trim() || '(sin nombre)';
    const course = document.getElementById('course').value;
    const now = new Date().toLocaleString('es-ES', {
      year: 'numeric',
      month: 'long',
      day: 'numeric',
      hour: '2-digit',
      minute: '2-digit'
    });
    
    // Animate result appearance
    result.style.opacity = '0';
    result.style.transform = 'translateY(-10px)';
    result.innerHTML = `
      <div style="display:flex;align-items:center;gap:12px">
        <span style="font-size:24px">✨</span>
        <div>
          <strong>¡Gracias, ${escapeHtml(name)}!</strong><br>
          Tu curso preferido: <em style="color:#2b6df6;font-weight:600">${escapeHtml(course)}</em><br>
          <small style="color:#6b7280">${now}</small>
        </div>
      </div>
    `;
    
    setTimeout(() => {
      result.style.transition = 'all 0.5s cubic-bezier(0.25, 0.46, 0.45, 0.94)';
      result.style.opacity = '1';
      result.style.transform = 'translateY(0)';
    }, 50);
    
    showToast('🎉 Formulario enviado exitosamente', 'success', 2500);
    
    // Animate form
    form.style.transform = 'scale(0.98)';
    setTimeout(() => form.style.transform = '', 200);
  });

  // Load courses
  async function loadCourses() {
    const list = document.getElementById('coursesList');
    list.innerHTML = '<div class="tasks-empty">Cargando cursos...</div>';
    try {
      const r = await api('courses');
      if (!r.ok) {
        list.innerHTML = '<div class="tasks-empty">✗ No se pudo cargar cursos</div>';
        return;
      }
      const j = await r.json();
      // Handle both response formats
      const courses = (j.data && j.data.courses) ? j.data.courses : 
                     (j.data && Array.isArray(j.data)) ? j.data :
                     (j.courses) ? j.courses : [];
      
      if (!courses.length) {
        list.innerHTML = '<div class="tasks-empty">📚 Aún no hay cursos disponibles</div>';
        return;
      }
      
      list.innerHTML = '';
      courses.forEach((course, index) => {
        const el = document.createElement('div');
        el.className = 'course-card';
        el.style.opacity = '0';
        el.style.transform = 'translateY(20px)';
        
        const levelClass = course.level || 'beginner';
        const levelText = {
          'beginner': 'Principiante',
          'intermediate': 'Intermedio',
          'advanced': 'Avanzado'
        }[levelClass] || 'Principiante';
        
        el.innerHTML = `
          <div class="course-title">${escapeHtml(course.name || 'Curso')}</div>
          <div class="course-description">${escapeHtml(course.description || 'Sin descripción')}</div>
          <span class="course-level ${levelClass}">${levelText}</span>
          <div class="course-meta">
            ${course.instructor ? `<div class="course-meta-item">👤 ${escapeHtml(course.instructor)}</div>` : ''}
            ${course.duration ? `<div class="course-meta-item">⏱️ ${escapeHtml(course.duration)}</div>` : ''}
          </div>
        `;
        
        list.appendChild(el);
        
        setTimeout(() => {
          el.style.transition = 'all 0.4s cubic-bezier(0.25, 0.46, 0.45, 0.94)';
          el.style.opacity = '1';
          el.style.transform = 'translateY(0)';
        }, index * 100);
      });
    } catch (e) {
      console.error(e);
      list.innerHTML = '<div class="tasks-empty">⚠ No se puede conectar al backend</div>';
    }
  }

  // Load statistics
  async function loadStats() {
    try {
      const r = await api('stats', {
        headers: { 'x-user-id': username || 'default' }
      });
      if (!r.ok) return;
      
      const j = await r.json();
      const stats = j.data || j;
      
      document.getElementById('statTasks').textContent = stats.totalTasks || 0;
      document.getElementById('statCompleted').textContent = stats.completedTasks || 0;
      document.getElementById('statCourses').textContent = stats.totalCourses || 0;
      
      const dbStatus = stats.databaseStatus || 'disconnected';
      const dbIcon = document.getElementById('statDbIcon');
      const dbStatusEl = document.getElementById('statDbStatus');
      
      if (dbStatus === 'connected') {
        dbIcon.textContent = '🟢';
        dbStatusEl.textContent = 'Conectado';
        dbStatusEl.style.color = '#16a34a';
      } else {
        dbIcon.textContent = '🔴';
        dbStatusEl.textContent = 'Offline';
        dbStatusEl.style.color = '#dc2626';
      }
      
      // Show dashboard
      const dashboard = document.getElementById('dashboard-stats');
      if (dashboard) {
        dashboard.style.display = 'block';
        dashboard.style.animation = 'floatUp 0.6s ease';
      }
    } catch (e) {
      console.error('Error loading stats:', e);
    }
  }

  // Course modal handlers
  const courseModal = document.getElementById('courseModal');
  const courseModalClose = document.getElementById('courseModalClose');
  const courseCancel = document.getElementById('courseCancel');
  const courseSave = document.getElementById('courseSave');
  const addCourseBtn = document.getElementById('addCourseBtn');

  function showCourseModal() {
    courseModal.setAttribute('aria-hidden', 'false');
    document.getElementById('courseName').focus();
  }

  function hideCourseModal() {
    courseModal.setAttribute('aria-hidden', 'true');
    // Reset form
    document.getElementById('courseName').value = '';
    document.getElementById('courseDescription').value = '';
    document.getElementById('courseInstructor').value = '';
    document.getElementById('courseDuration').value = '';
    document.getElementById('courseLevel').value = 'beginner';
  }

  if (addCourseBtn) {
    addCourseBtn.addEventListener('click', showCourseModal);
  }
  if (courseModalClose) courseModalClose.addEventListener('click', hideCourseModal);
  if (courseCancel) courseCancel.addEventListener('click', hideCourseModal);

  if (courseSave) {
    courseSave.addEventListener('click', async () => {
      const name = document.getElementById('courseName').value.trim();
      if (!name) {
        showToast('✏️ El nombre del curso es requerido', 'error', 2000);
        return;
      }

      courseSave.disabled = true;
      courseSave.textContent = '⏳ Guardando...';

      try {
        const courseData = {
          name,
          description: document.getElementById('courseDescription').value.trim(),
          instructor: document.getElementById('courseInstructor').value.trim(),
          duration: document.getElementById('courseDuration').value.trim(),
          level: document.getElementById('courseLevel').value
        };

        console.log('Enviando datos del curso:', courseData);

        const r = await api('courses', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(courseData)
        });

        console.log('Respuesta del servidor - Status:', r.status, 'OK:', r.ok);

        if (!r.ok) {
          let errorData = {};
          try {
            const text = await r.text();
            console.error('Error response text:', text);
            errorData = JSON.parse(text);
          } catch (parseError) {
            console.error('Error parsing error response:', parseError);
            errorData = { message: `Error ${r.status}: ${r.statusText}` };
          }
          
          const errorMsg = errorData.message || errorData.error || errorData.code || `Error ${r.status}: No se pudo crear el curso`;
          throw new Error(errorMsg);
        }

        let responseData = {};
        try {
          const text = await r.text();
          console.log('Response text:', text);
          responseData = JSON.parse(text);
          console.log('Parsed response:', responseData);
        } catch (parseError) {
          console.error('Error parsing response:', parseError);
          throw new Error('Error al procesar la respuesta del servidor');
        }
        
        // Verificar que el curso se creó correctamente
        // La respuesta puede ser: {status: "success", data: {...}} o directamente el curso
        const course = responseData.data || responseData;
        
        if (responseData.status === 'success' || course.id || course.name) {
          showToast('✨ Curso creado exitosamente', 'success', 2000);
          hideCourseModal();
          // Esperar un poco antes de recargar
          setTimeout(() => {
            loadCourses();
            loadStats();
          }, 500);
        } else {
          console.error('Respuesta inesperada:', responseData);
          throw new Error('Respuesta inesperada del servidor');
        }
      } catch (e) {
        console.error('Error completo al crear curso:', e);
        const errorMsg = e.message || 'Error al crear el curso';
        showToast(`❌ ${errorMsg}`, 'error', 5000);
      } finally {
        courseSave.disabled = false;
        courseSave.textContent = '💾 Guardar';
      }
    });
  }

  // Update navigation to show/hide sections
  document.querySelectorAll('.nav a').forEach(link => {
    link.addEventListener('click', (e) => {
      e.preventDefault();
      const target = link.getAttribute('href').substring(1);
      
      // Hide all sections
      document.querySelectorAll('section.card').forEach(section => {
        section.style.display = 'none';
      });
      
      // Show target section
      if (target === 'home') {
        document.getElementById('dashboard-stats').style.display = 'block';
        document.getElementById('tasks').style.display = 'block';
      } else if (target === 'tasks') {
        document.getElementById('tasks').style.display = 'block';
      } else if (target === 'courses') {
        document.getElementById('courses').style.display = 'block';
      } else {
        document.getElementById(target)?.style.setProperty('display', 'block');
      }
      
      // Smooth scroll
      document.getElementById(target === 'home' ? 'dashboard-stats' : target)?.scrollIntoView({ behavior: 'smooth' });
    });
  });

  // Initial load
  loadTasks().catch(() => {});
  loadCourses().catch(() => {});
  setTimeout(() => loadStats(), 2000); // Load stats after backend is ready

  function escapeHtml(s) { return String(s).replace(/[&<>"]|'/g, (m) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[m])); }
});
