/* Thiruvizha — Function & Festival Planner
   All data is kept in the browser's localStorage. No server required. */

const STORAGE_KEY = 'thiruvizha-planner-v1';

const CATEGORIES = {
  cleaning: { label: 'Deep Cleaning', icon: '🧹' },
  shopping: { label: 'Shopping', icon: '🛍️' },
  decorations: { label: 'Decorations', icon: '🎊' },
  sweets: { label: 'Sweets', icon: '🍬' },
  guests: { label: 'Guest list', icon: '👥' },
};

const EXPENSE_CATEGORIES = ['Groceries', 'Decorations', 'Sweets', 'Gifts', 'Travel', 'Other'];
const TYPE_ICONS = {
  Pongal: '🌾', Diwali: '🪔', Wedding: '💍',
  Housewarming: '🏡', Birthday: '🎂', 'Other festival': '🎉',
};

let state;
let currentTab = 'checklist';
let currentFilter = 'all';
let editingEventId = null;

const $ = (selector) => document.querySelector(selector);
const esc = (value) => String(value ?? '').replace(/[&<>"']/g, (ch) => ({
  '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
}[ch]));
const uid = () => Math.random().toString(36).slice(2, 9) + Date.now().toString(36).slice(-4);
const money = (value) => '₹' + Math.round(Number(value) || 0).toLocaleString('en-IN');
const today = () => new Date().toISOString().slice(0, 10);

state = loadState();

function prettyDate(value) {
  if (!value) return 'Date not set';
  const date = new Date(value + 'T00:00:00');
  if (Number.isNaN(date.getTime())) return value;
  return date.toLocaleDateString('en-IN', { day: 'numeric', month: 'long', year: 'numeric' });
}

function shortDate(value) {
  if (!value) return 'No date';
  const date = new Date(value + 'T00:00:00');
  if (Number.isNaN(date.getTime())) return value;
  return date.toLocaleDateString('en-IN', { day: 'numeric', month: 'short', year: 'numeric' });
}

/* ---------------- Sample data ---------------- */

function seedState() {
  const pongal = {
    id: uid(), name: 'Pongal Celebration', type: 'Pongal', date: '2027-01-14', budget: 25000,
    members: [
      { id: 'm1', name: 'Anjali' }, { id: 'm2', name: 'Rahul' },
      { id: 'm3', name: 'Meera' }, { id: 'm4', name: 'Grandma' },
    ],
    tasks: [
      { id: 't1', title: 'Deep clean the living room and pooja corner', category: 'cleaning', assignedTo: 'm1', due: '2027-01-10', done: true },
      { id: 't2', title: 'Wash and iron festive clothes', category: 'cleaning', assignedTo: 'm4', due: '2027-01-12', done: false },
      { id: 't3', title: 'Buy rice, dal, jaggery and ghee', category: 'shopping', assignedTo: 'm2', due: '2027-01-11', done: true },
      { id: 't4', title: 'Pick up fresh sugarcane', category: 'shopping', assignedTo: 'm2', due: '2027-01-13', done: false },
      { id: 't5', title: 'Draw kolam at the entrance', category: 'decorations', assignedTo: 'm3', due: '2027-01-14', done: false },
      { id: 't6', title: 'String marigold garlands', category: 'decorations', assignedTo: 'm1', due: '2027-01-13', done: false },
      { id: 't7', title: 'Cook ven pongal and sweet pongal', category: 'sweets', assignedTo: 'm4', due: '2027-01-14', done: false },
      { id: 't8', title: 'Arrange banana leaves and plantain', category: 'sweets', assignedTo: 'm3', due: '2027-01-14', done: false },
      { id: 't9', title: 'Send invitations to relatives', category: 'guests', assignedTo: 'm1', due: '2027-01-05', done: true },
    ],
    guests: [
      { id: 'g1', name: 'Uncle Suresh & family', group: 'Relatives', status: 'Confirmed' },
      { id: 'g2', name: 'Aunty Kavitha', group: 'Relatives', status: 'Confirmed' },
      { id: 'g3', name: 'Priya and Arjun', group: 'Friends', status: 'Invited' },
      { id: 'g4', name: 'Neighbours — 12th Street', group: 'Neighbours', status: 'Invited' },
      { id: 'g5', name: 'Grandpa', group: 'Family', status: 'Confirmed' },
      { id: 'g6', name: 'Nisha', group: 'Friends', status: 'Declined' },
    ],
    expenses: [
      { id: 'e1', title: 'Rice, dal and jaggery', amount: 3200, category: 'Groceries', paidBy: 'm2' },
      { id: 'e2', title: 'Marigold flowers and kolam powder', amount: 1450, category: 'Decorations', paidBy: 'm3' },
      { id: 'e3', title: 'Ghee and nuts', amount: 2800, category: 'Groceries', paidBy: 'm2' },
      { id: 'e4', title: 'New pooja lamp', amount: 1200, category: 'Decorations', paidBy: 'm1' },
    ],
  };

  const wedding = {
    id: uid(), name: 'Sister’s Wedding', type: 'Wedding', date: '2027-05-16', budget: 90000,
    members: [{ id: 'w1', name: 'Anjali' }, { id: 'w2', name: 'Rahul' }, { id: 'w3', name: 'Mom' }],
    tasks: [
      { id: 'wt1', title: 'Book the wedding hall', category: 'shopping', assignedTo: 'w1', due: '2027-02-01', done: true },
      { id: 'wt2', title: 'Deep clean guest rooms', category: 'cleaning', assignedTo: 'w3', due: '2027-05-10', done: false },
      { id: 'wt3', title: 'Order wedding invitations', category: 'guests', assignedTo: 'w2', due: '2027-03-15', done: false },
      { id: 'wt4', title: 'Finalise sweet menu', category: 'sweets', assignedTo: 'w3', due: '2027-04-20', done: false },
      { id: 'wt5', title: 'Decorate the reception stage', category: 'decorations', assignedTo: 'w1', due: '2027-05-15', done: false },
    ],
    guests: [
      { id: 'wg1', name: 'Patel family', group: 'Relatives', status: 'Invited' },
      { id: 'wg2', name: 'College friends', group: 'Friends', status: 'Confirmed' },
    ],
    expenses: [
      { id: 'we1', title: 'Wedding hall advance', amount: 25000, category: 'Other', paidBy: 'w1' },
    ],
  };

  return { events: [pongal, wedding], activeEventId: pongal.id };
}

function normalizeEvent(event) {
  event.members = Array.isArray(event.members) ? event.members : [];
  event.tasks = Array.isArray(event.tasks) ? event.tasks : [];
  event.guests = Array.isArray(event.guests) ? event.guests : [];
  event.expenses = Array.isArray(event.expenses) ? event.expenses : [];
  event.budget = Number(event.budget) || 0;
  event.name = event.name || 'Untitled celebration';
  event.type = event.type || 'Other festival';
  return event;
}

function loadState() {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (raw) {
      const parsed = JSON.parse(raw);
      if (parsed && Array.isArray(parsed.events)) {
        parsed.events.forEach(normalizeEvent);
        if (!parsed.events.some((event) => event.id === parsed.activeEventId)) {
          parsed.activeEventId = parsed.events[0] ? parsed.events[0].id : null;
        }
        return parsed;
      }
    }
  } catch (error) {
    console.warn('Saved planner data could not be read:', error);
  }
  return seedState();
}

function saveState() {
  try {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch (error) {
    console.warn('Planner data could not be saved:', error);
  }
}

function activeEvent() {
  return state.events.find((event) => event.id === state.activeEventId) || null;
}

function memberName(event, id) {
  const member = event.members.find((item) => item.id === id);
  return member ? member.name : 'Unassigned';
}

/* ---------------- Rendering ---------------- */

function render() {
  renderEvents();
  renderHeader();
  renderStats();
  renderFilters();
  renderTasks();
  renderGuests();
  renderBudget();
  renderFamily();
}

function renderEvents() {
  const list = $('#event-list');
  if (!state.events.length) {
    list.innerHTML = '<div class="empty" style="padding:18px 10px;color:rgba(255,255,255,.7);border-color:rgba(255,255,255,.25)"><span>🎉</span>Add your first celebration</div>';
    return;
  }
  list.innerHTML = state.events.map((event) => {
    const done = event.tasks.filter((task) => task.done).length;
    const percent = event.tasks.length ? Math.round((done / event.tasks.length) * 100) : 0;
    const icon = TYPE_ICONS[event.type] || '🎉';
    return `<button type="button" class="event-card ${event.id === state.activeEventId ? 'active' : ''}" data-action="select-event" data-id="${esc(event.id)}">
      <span class="event-emoji" aria-hidden="true">${icon}</span>
      <span class="event-card-text">
        <span class="event-card-name">${esc(event.name)}</span>
        <span class="event-card-date">${esc(shortDate(event.date))}</span>
        <span class="event-mini-progress"><span style="width:${percent}%"></span></span>
      </span>
    </button>`;
  }).join('');
}

function renderHeader() {
  const event = activeEvent();
  $('#event-title').textContent = event ? event.name : 'No celebration yet';
  $('#event-type-label').textContent = event ? event.type : 'Planner';

  let meta = 'Use the + button to start planning.';
  if (event) {
    meta = shortDate(event.date);
    if (event.date) {
      const days = Math.ceil((new Date(event.date + 'T00:00:00') - new Date(today() + 'T00:00:00')) / 86400000);
      if (days > 0) meta += ` · ${days} day${days === 1 ? '' : 's'} to go`;
      else if (days === 0) meta += ' · Today!';
      else meta += ' · Date has passed';
    }
  }
  $('#event-date').textContent = meta;
}

function renderStats() {
  const event = activeEvent();
  const tasks = event ? event.tasks : [];
  const done = tasks.filter((task) => task.done).length;
  const guests = event ? event.guests : [];
  const confirmed = guests.filter((guest) => guest.status === 'Confirmed').length;
  const spent = event ? event.expenses.reduce((sum, item) => sum + (Number(item.amount) || 0), 0) : 0;
  const left = event ? event.budget - spent : 0;

  $('#stats').innerHTML = `
    <div class="stat-card"><div class="stat-top"><span class="stat-label">Checklist</span><span class="stat-icon pink">✅</span></div>
      <div class="stat-value">${tasks.length ? Math.round((done / tasks.length) * 100) + '%' : '—'}</div>
      <div class="stat-note">${done} of ${tasks.length} tasks complete</div></div>
    <div class="stat-card"><div class="stat-top"><span class="stat-label">Still to do</span><span class="stat-icon green">📝</span></div>
      <div class="stat-value">${tasks.length - done}</div>
      <div class="stat-note">tasks waiting on the family</div></div>
    <div class="stat-card"><div class="stat-top"><span class="stat-label">Guests</span><span class="stat-icon blue">👥</span></div>
      <div class="stat-value">${confirmed}/${guests.length}</div>
      <div class="stat-note">have confirmed attendance</div></div>
    <div class="stat-card"><div class="stat-top"><span class="stat-label">Budget left</span><span class="stat-icon orange">💰</span></div>
      <div class="stat-value">${money(left)}</div>
      <div class="stat-note">of ${money(event ? event.budget : 0)} planned</div></div>`;
}

function renderFilters() {
  const event = activeEvent();
  const tasks = event ? event.tasks : [];
  const options = [{ id: 'all', label: 'All tasks', icon: '📋', count: tasks.length }].concat(
    Object.keys(CATEGORIES).map((key) => ({
      id: key,
      label: CATEGORIES[key].label,
      icon: CATEGORIES[key].icon,
      count: tasks.filter((task) => task.category === key).length,
    }))
  );
  $('#task-filters').innerHTML = options.map((option) =>
    `<button type="button" class="chip ${currentFilter === option.id ? 'active' : ''}" data-action="set-filter" data-filter="${option.id}">${option.icon} ${esc(option.label)} (${option.count})</button>`
  ).join('');
}

function renderTasks() {
  const event = activeEvent();
  const container = $('#task-list');
  const tasks = event ? event.tasks.filter((task) => currentFilter === 'all' || task.category === currentFilter) : [];

  const allTasks = event ? event.tasks : [];
  const doneAll = allTasks.filter((task) => task.done).length;
  const percent = allTasks.length ? Math.round((doneAll / allTasks.length) * 100) : 0;
  $('#checklist-progress').style.width = percent + '%';
  $('#checklist-progress-label').textContent = `${doneAll} of ${allTasks.length} done`;

  const categorySelect = $('#tab-checklist [name="category"]');
  const previousCategory = categorySelect.value;
  categorySelect.innerHTML = Object.keys(CATEGORIES).map((key) =>
    `<option value="${key}">${CATEGORIES[key].icon} ${esc(CATEGORIES[key].label)}</option>`
  ).join('');
  if (CATEGORIES[previousCategory]) categorySelect.value = previousCategory;

  const assigneeSelect = $('#tab-checklist [name="assignee"]');
  const previousAssignee = assigneeSelect.value;
  assigneeSelect.innerHTML = '<option value="">Unassigned</option>' + (event ? event.members : []).map((member) =>
    `<option value="${esc(member.id)}">${esc(member.name)}</option>`
  ).join('');
  if ([...assigneeSelect.options].some((option) => option.value === previousAssignee)) {
    assigneeSelect.value = previousAssignee;
  }

  if (!tasks.length) {
    container.innerHTML = `<div class="empty"><span>🧹</span>${event ? 'No tasks here yet. Add one above to get started.' : 'Create a celebration to start your checklist.'}</div>`;
    return;
  }

  const sorted = [...tasks].sort((a, b) => Number(a.done) - Number(b.done) || (a.due || '9999').localeCompare(b.due || '9999'));
  container.innerHTML = sorted.map((task) => {
    const category = CATEGORIES[task.category] || { label: task.category || 'Other', icon: '📌' };
    const overdue = !task.done && task.due && task.due < today();
    return `<div class="task-item ${task.done ? 'done' : ''}">
      <input type="checkbox" class="task-check" data-action="toggle-task" data-id="${esc(task.id)}" ${task.done ? 'checked' : ''} aria-label="Mark ${esc(task.title)} done" />
      <div class="task-body">
        <div class="task-title">${esc(task.title)}</div>
        <div class="task-meta">
          <span class="badge ${esc(task.category)}">${category.icon} ${esc(category.label)}</span>
          <span class="badge person">👤 ${esc(memberName(event, task.assignedTo))}</span>
          ${task.due ? `<span class="badge ${overdue ? 'overdue' : 'date'}">📅 ${esc(shortDate(task.due))}${overdue ? ' · overdue' : ''}</span>` : ''}
        </div>
      </div>
      <button type="button" class="delete-btn" data-action="delete-task" data-id="${esc(task.id)}" title="Delete task" aria-label="Delete task">×</button>
    </div>`;
  }).join('');
}

function renderGuests() {
  const event = activeEvent();
  const guests = event ? event.guests : [];
  const counts = {
    Invited: guests.filter((guest) => guest.status === 'Invited').length,
    Confirmed: guests.filter((guest) => guest.status === 'Confirmed').length,
    Declined: guests.filter((guest) => guest.status === 'Declined').length,
  };
  $('#guest-pills').innerHTML = Object.keys(counts).map((status) =>
    `<span class="pill ${status.toLowerCase()}">${counts[status]} ${status}</span>`
  ).join('');

  const list = $('#guest-list');
  if (!guests.length) {
    list.innerHTML = `<div class="empty"><span>👥</span>${event ? 'No guests added yet. Invite someone above.' : 'Create a celebration to build a guest list.'}</div>`;
    return;
  }
  list.innerHTML = guests.map((guest, index) => {
    const status = ['Invited', 'Confirmed', 'Declined'].includes(guest.status) ? guest.status : 'Invited';
    const initials = String(guest.name).trim().split(/\s+/).slice(0, 2).map((part) => part[0] || '').join('').toUpperCase();
    return `<div class="guest-item">
      <span class="avatar g${(index % 3) + 1}">${esc(initials)}</span>
      <div class="guest-info"><div class="guest-name">${esc(guest.name)}</div><div class="guest-group">${esc(guest.group || 'No group')}</div></div>
      <select class="status-select ${status.toLowerCase()}" data-action="set-guest-status" data-id="${esc(guest.id)}" aria-label="RSVP status for ${esc(guest.name)}">
        ${['Invited', 'Confirmed', 'Declined'].map((option) => `<option ${option === status ? 'selected' : ''}>${option}</option>`).join('')}
      </select>
      <button type="button" class="delete-btn" data-action="delete-guest" data-id="${esc(guest.id)}" title="Remove guest" aria-label="Remove guest">×</button>
    </div>`;
  }).join('');
}

function renderBudget() {
  const event = activeEvent();
  const expenses = event ? event.expenses : [];
  const budget = event ? event.budget : 0;
  const spent = expenses.reduce((sum, item) => sum + (Number(item.amount) || 0), 0);
  const left = budget - spent;

  $('#budget-amount').value = budget;
  $('#budget-spent').textContent = money(spent);
  $('#budget-left').textContent = money(left);
  $('#budget-progress').style.width = (budget > 0 ? Math.min((spent / budget) * 100, 100) : 0) + '%';

  const note = $('#budget-note');
  if (budget <= 0) {
    note.textContent = 'Set a total budget above to track spending.';
    note.classList.remove('over');
  } else if (left < 0) {
    note.textContent = `${money(Math.abs(left))} over budget — time to rethink a few expenses.`;
    note.classList.add('over');
  } else {
    note.textContent = `${money(left)} still available for the celebration.`;
    note.classList.remove('over');
  }

  const groups = {};
  expenses.forEach((item) => { groups[item.category] = (groups[item.category] || 0) + (Number(item.amount) || 0); });
  const breakdown = $('#budget-breakdown');
  const entries = Object.entries(groups).sort((a, b) => b[1] - a[1]);
  breakdown.innerHTML = `<div class="breakdown-title">Where the money goes</div>` + (entries.length ? entries.map(([category, amount], index) => {
    const colors = ['#d97a16', '#8f2247', '#7956a8', '#3c6fa8', '#2f805e', '#b0856b'];
    return `<div class="break-row">
      <div class="break-label"><span>${esc(category)}</span><span>${money(amount)}</span></div>
      <div class="break-track"><div class="break-fill" style="width:${spent ? (amount / spent) * 100 : 0}%;background:${colors[index % colors.length]}"></div></div>
    </div>`;
  }).join('') : '<div class="stat-note">No expenses recorded yet.</div>');

  const expenseCategory = $('#tab-budget [name="category"]');
  const previousExpenseCategory = expenseCategory.value;
  expenseCategory.innerHTML = EXPENSE_CATEGORIES.map((category) => `<option>${category}</option>`).join('');
  if (EXPENSE_CATEGORIES.includes(previousExpenseCategory)) expenseCategory.value = previousExpenseCategory;

  const paidBySelect = $('#tab-budget [name="paidBy"]');
  const previousPayer = paidBySelect.value;
  paidBySelect.innerHTML = (event && event.members.length ? event.members : [{ id: '', name: 'Unknown' }]).map((member) =>
    `<option value="${esc(member.id)}">${esc(member.name)}</option>`
  ).join('');
  if ([...paidBySelect.options].some((option) => option.value === previousPayer)) paidBySelect.value = previousPayer;

  const list = $('#expense-list');
  if (!expenses.length) {
    list.innerHTML = `<div class="empty"><span>🧾</span>${event ? 'No expenses yet. Add what you have bought.' : 'Create a celebration to track a budget.'}</div>`;
    return;
  }
  list.innerHTML = [...expenses].reverse().map((item) => `<div class="expense-item">
    <div class="expense-info">
      <div class="expense-title">${esc(item.title)}</div>
      <div class="expense-meta">${esc(item.category)} · Paid by ${esc(memberName(event, item.paidBy))}</div>
    </div>
    <span class="expense-amount">${money(item.amount)}</span>
    <button type="button" class="delete-btn" data-action="delete-expense" data-id="${esc(item.id)}" title="Delete expense" aria-label="Delete expense">×</button>
  </div>`).join('');
}

function renderFamily() {
  const event = activeEvent();
  const members = event ? event.members : [];
  const list = $('#member-list');
  if (!members.length) {
    list.innerHTML = `<div class="empty" style="grid-column:1/-1"><span>🏠</span>${event ? 'Add family members, then assign tasks to them.' : 'Create a celebration to add family members.'}</div>`;
    return;
  }
  list.innerHTML = members.map((member, index) => {
    const assigned = event.tasks.filter((task) => task.assignedTo === member.id);
    const done = assigned.filter((task) => task.done).length;
    return `<div class="member-item">
      <span class="avatar g${(index % 3) + 1}">${esc(member.name.trim().split(/\s+/).slice(0, 2).map((part) => part[0] || '').join('').toUpperCase())}</span>
      <div class="member-info"><div class="member-name">${esc(member.name)}</div>
        <div class="member-count">${assigned.length} task${assigned.length === 1 ? '' : 's'} assigned${assigned.length ? ` · ${done} done` : ''}</div></div>
      <button type="button" class="delete-btn" data-action="delete-member" data-id="${esc(member.id)}" title="Remove member" aria-label="Remove member">×</button>
    </div>`;
  }).join('');
}

/* ---------------- Modal ---------------- */

function openEventModal(id = null) {
  editingEventId = id;
  const event = id ? state.events.find((item) => item.id === id) : null;
  const form = $('[data-form="save-event"]');
  form.reset();
  const nameField = form.elements.namedItem('name');
  const typeField = form.elements.namedItem('type');
  const dateField = form.elements.namedItem('date');
  const budgetField = form.elements.namedItem('budget');

  if (event) {
    nameField.value = event.name;
    typeField.value = event.type;
    dateField.value = event.date || '';
    budgetField.value = event.budget;
    $('#modal-title').textContent = 'Edit celebration';
    form.querySelector('[type="submit"]').textContent = 'Save changes';
  } else {
    const nextWeek = new Date();
    nextWeek.setDate(nextWeek.getDate() + 14);
    dateField.value = nextWeek.toISOString().slice(0, 10);
    $('#modal-title').textContent = 'New celebration';
    form.querySelector('[type="submit"]').textContent = 'Add celebration';
  }
  $('#modal-backdrop').classList.remove('hidden');
  nameField.focus();
}

function closeEventModal() {
  $('#modal-backdrop').classList.add('hidden');
  editingEventId = null;
}

/* ---------------- Events ---------------- */

document.addEventListener('click', (event) => {
  const button = event.target.closest('button[data-action]');
  if (!button) {
    if (event.target.id === 'modal-backdrop') closeEventModal();
    return;
  }
  const { action, id } = button.dataset;
  const current = activeEvent();

  switch (action) {
    case 'select-event':
      state.activeEventId = id;
      currentFilter = 'all';
      saveState();
      render();
      break;
    case 'open-event-modal':
      openEventModal();
      break;
    case 'edit-event':
      if (current) openEventModal(current.id);
      break;
    case 'close-modal':
      closeEventModal();
      break;
    case 'delete-event':
      if (current && confirm(`Delete “${current.name}” and all of its tasks, guests and expenses?`)) {
        state.events = state.events.filter((item) => item.id !== current.id);
        state.activeEventId = state.events.length ? state.events[0].id : null;
        currentFilter = 'all';
        saveState();
        render();
      }
      break;
    case 'switch-tab':
      currentTab = button.dataset.tab;
      document.querySelectorAll('.tab').forEach((tab) => tab.classList.toggle('active', tab === button));
      document.querySelectorAll('.tab-panel').forEach((panel) => panel.classList.toggle('active', panel.id === 'tab-' + currentTab));
      break;
    case 'set-filter':
      currentFilter = button.dataset.filter;
      renderFilters();
      renderTasks();
      break;
    case 'toggle-task':
      break; // handled by the change listener
    case 'delete-task':
      if (current) { current.tasks = current.tasks.filter((task) => task.id !== id); saveState(); render(); }
      break;
    case 'delete-guest':
      if (current) { current.guests = current.guests.filter((guest) => guest.id !== id); saveState(); render(); }
      break;
    case 'delete-expense':
      if (current) { current.expenses = current.expenses.filter((item) => item.id !== id); saveState(); render(); }
      break;
    case 'delete-member': {
      if (!current) break;
      const member = current.members.find((item) => item.id === id);
      const count = current.tasks.filter((task) => task.assignedTo === id).length;
      if (!confirm(count ? `Remove ${member ? member.name : 'this member'}? Their ${count} task${count === 1 ? '' : 's'} will become unassigned.` : `Remove ${member ? member.name : 'this member'}?`)) break;
      current.members = current.members.filter((item) => item.id !== id);
      current.tasks.forEach((task) => { if (task.assignedTo === id) task.assignedTo = ''; });
      saveState();
      render();
      break;
    }
  }
});

document.addEventListener('change', (event) => {
  const target = event.target;
  const current = activeEvent();

  if (target.matches('input[data-action="toggle-task"]') && current) {
    const task = current.tasks.find((item) => item.id === target.dataset.id);
    if (task) { task.done = target.checked; saveState(); render(); }
    return;
  }
  if (target.matches('select[data-action="set-guest-status"]') && current) {
    const guest = current.guests.find((item) => item.id === target.dataset.id);
    if (guest) { guest.status = target.value; saveState(); render(); }
    return;
  }
  if (target.id === 'budget-amount' && current) {
    current.budget = Math.max(0, Number(target.value) || 0);
    saveState();
    renderStats();
    renderEvents();
    renderBudget();
  }
});

document.addEventListener('submit', (event) => {
  const form = event.target.closest('[data-form]');
  if (!form) return;
  event.preventDefault();
  const current = activeEvent();
  const value = (name) => form.elements.namedItem(name).value.trim();

  switch (form.dataset.form) {
    case 'save-event': {
      const name = value('name');
      if (!name) return;
      const details = { name, type: value('type'), date: value('date'), budget: Math.max(0, Number(value('budget')) || 0) };
      if (editingEventId) {
        const existing = state.events.find((item) => item.id === editingEventId);
        if (existing) Object.assign(existing, details);
      } else {
        const created = normalizeEvent({ id: uid(), ...details, members: [], tasks: [], guests: [], expenses: [] });
        state.events.push(created);
        state.activeEventId = created.id;
        currentFilter = 'all';
      }
      closeEventModal();
      saveState();
      render();
      return;
    }
    case 'add-task':
      if (!current || !value('title')) return;
      current.tasks.push({
        id: uid(), title: value('title'), category: value('category'),
        assignedTo: value('assignee'), due: value('due'), done: false,
      });
      break;
    case 'add-guest':
      if (!current || !value('name')) return;
      current.guests.push({ id: uid(), name: value('name'), group: value('group'), status: value('status') || 'Invited' });
      break;
    case 'add-expense':
      if (!current || !value('title')) return;
      current.expenses.push({
        id: uid(), title: value('title'), amount: Math.max(0, Number(value('amount')) || 0),
        category: value('category'), paidBy: value('paidBy'),
      });
      break;
    case 'add-member':
      if (!current || !value('name')) return;
      current.members.push({ id: uid(), name: value('name') });
      break;
  }

  form.reset();
  saveState();
  render();
});

document.addEventListener('keydown', (event) => {
  if (event.key === 'Escape' && !$('#modal-backdrop').classList.contains('hidden')) closeEventModal();
});

render();
