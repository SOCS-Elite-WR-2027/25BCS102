package com.example.thiruvizha;

import android.app.Activity;
import android.app.AlertDialog;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.PorterDuff;
import android.graphics.Typeface;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.LayerDrawable;
import android.os.Bundle;
import android.text.InputType;
import android.view.View;
import android.view.ViewGroup;
import android.widget.AdapterView;
import android.widget.ArrayAdapter;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.ScrollView;
import android.widget.Spinner;
import android.widget.TextView;
import android.widget.Toast;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Collections;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/** A fully native Android UI: no WebView, no HTML, no external UI libraries. */
public class MainActivity extends Activity {

    private static final String[] CATEGORY_IDS = {"cleaning", "shopping", "decorations", "sweets", "guests"};
    private static final String[] CATEGORY_LABELS = {
            "Deep Cleaning", "Shopping", "Decorations", "Sweets", "Guest list"
    };
    private static final String[] EXPENSE_CATEGORIES = {
            "Groceries", "Decorations", "Sweets", "Gifts", "Travel", "Other"
    };
    private static final String[] OCCASIONS = {
            "Pongal", "Diwali", "Wedding", "Housewarming", "Birthday", "Other festival"
    };
    private static final String[] RSVP_STATUSES = {"Invited", "Confirmed", "Declined"};

    private static final int INK = Color.parseColor("#2D202B");
    private static final int MUTED = Color.parseColor("#867582");
    private static final int PRIMARY = Color.parseColor("#8F2247");
    private static final int ACCENT = Color.parseColor("#D97A16");
    private static final int GREEN = Color.parseColor("#2F805E");
    private static final int LINE = Color.parseColor("#ECE1E6");
    private static final int BG = Color.parseColor("#FBF7F4");

    private PlannerData.AppData data;
    private LinearLayout eventRow;
    private LinearLayout content;
    private LinearLayout tabsRow;
    private LinearLayout statsBox;
    private TextView titleView;
    private TextView typeView;
    private TextView dateView;
    private String currentTab = "checklist";
    private String currentFilter = "all";
    private String currentStatus = "all";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        data = Store.load(this);
        buildUi();
        render();
    }

    /* ---------------- Screen skeleton ---------------- */

    private void buildUi() {
        int pad = dp(20);

        LinearLayout root = col();
        root.setBackgroundColor(BG);
        root.setLayoutParams(new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

        LinearLayout header = col();
        header.setPadding(pad, dp(24), pad, dp(8));
        typeView = label("PLANNER", 11, ACCENT, true);
        titleView = label("", 26, INK, true);
        dateView = label("", 13, MUTED, false);
        header.addView(typeView);
        header.addView(titleView);
        header.addView(dateView);

        LinearLayout actions = row();
        actions.addView(button("+ New event", v -> showEventDialog(null)));
        actions.addView(spacer(dp(8)));
        actions.addView(button("Edit", v -> {
            PlannerData.Event event = active();
            if (event != null) showEventDialog(event);
        }));
        actions.addView(spacer(dp(8)));
        actions.addView(button("Delete", v -> {
            PlannerData.Event event = active();
            if (event != null) confirm("Delete " + event.name + " and all its tasks, guests and expenses?", () -> {
                data.events.remove(event);
                data.activeId = data.events.isEmpty() ? null : data.events.get(0).id;
                currentFilter = "all";
                currentStatus = "all";
                Store.save(this, data);
                render();
            });
        }));
        header.addView(actions);
        root.addView(header);

        HorizontalScrollView eventScroller = new HorizontalScrollView(this);
        eventScroller.setHorizontalScrollBarEnabled(false);
        eventRow = row();
        eventRow.setPadding(pad, dp(8), pad, dp(10));
        eventScroller.addView(eventRow);
        root.addView(eventScroller);

        statsBox = col();
        statsBox.setPadding(pad, dp(4), pad, dp(8));
        root.addView(statsBox);

        tabsRow = row();
        tabsRow.setPadding(pad, dp(4), pad, dp(6));
        root.addView(tabsRow);

        ScrollView scroller = new ScrollView(this);
        content = col();
        content.setPadding(pad, dp(8), pad, dp(48));
        scroller.addView(content);
        root.addView(scroller, new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        setContentView(root);
    }

    private void render() {
        PlannerData.Event event = active();
        titleView.setText(event == null ? "No celebration yet" : event.name);
        typeView.setText(event == null ? "PLANNER" : event.type.toUpperCase(Locale.ENGLISH));
        dateView.setText(eventMeta(event));
        renderEvents();
        renderStats();
        renderTabs();
        renderContent();
    }

    private PlannerData.Event active() {
        for (PlannerData.Event event : data.events) {
            if (event.id.equals(data.activeId)) return event;
        }
        return null;
    }

    /* ---------------- Header, events, stats, tabs ---------------- */

    private void renderEvents() {
        eventRow.removeAllViews();
        Button add = button("+", v -> showEventDialog(null));
        primaryStyle(add);
        eventRow.addView(add);

        for (final PlannerData.Event event : data.events) {
            String caption = event.name + "\n" + shortDate(event.date);
            Button chip = button(caption, v -> {
                data.activeId = event.id;
                currentFilter = "all";
                currentStatus = "all";
                Store.save(this, data);
                render();
            });
            if (event.id.equals(data.activeId)) primaryStyle(chip);
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            lp.setMargins(dp(8), 0, 0, 0);
            chip.setLayoutParams(lp);
            eventRow.addView(chip);
        }
    }

    private void renderStats() {
        statsBox.removeAllViews();
        PlannerData.Event event = active();
        List<PlannerData.Task> tasks = event == null ? Collections.emptyList() : event.tasks;
        int done = 0;
        for (PlannerData.Task task : tasks) if (task.done) done++;
        int percent = tasks.isEmpty() ? 0 : Math.round(done * 100f / tasks.size());
        int confirmed = 0;
        if (event != null) {
            for (PlannerData.Guest guest : event.guests) {
                if ("Confirmed".equals(guest.status)) confirmed++;
            }
        }
        int spent = 0;
        if (event != null) {
            for (PlannerData.Expense expense : event.expenses) spent += expense.amount;
        }
        int left = event == null ? 0 : event.budget - spent;

        LinearLayout first = row();
        first.addView(statCard("CHECKLIST", tasks.isEmpty() ? "-" : percent + "%", done + " of " + tasks.size() + " tasks done", PRIMARY));
        first.addView(spacer(dp(10)));
        first.addView(statCard("STILL TO DO", String.valueOf(tasks.size() - done), "tasks waiting on the family", GREEN));

        LinearLayout second = row();
        second.addView(statCard("GUESTS", confirmed + "/" + (event == null ? 0 : event.guests.size()), "confirmed attendance", Color.parseColor("#3C6FA8")));
        second.addView(spacer(dp(10)));
        second.addView(statCard("BUDGET LEFT", money(left), "of " + money(event == null ? 0 : event.budget) + " planned", ACCENT));

        statsBox.addView(first);
        statsBox.addView(second);
    }

    private void renderTabs() {
        tabsRow.removeAllViews();
        String[][] tabs = {
                {"checklist", "Checklist"}, {"guests", "Guests"},
                {"budget", "Budget"}, {"family", "Family"}
        };
        for (final String[] tab : tabs) {
            Button button = button(tab[1], v -> {
                currentTab = tab[0];
                renderTabs();
                renderContent();
            });
            if (tab[0].equals(currentTab)) primaryStyle(button);
            button.setLayoutParams(new LinearLayout.LayoutParams(0,
                    ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
            tabsRow.addView(button);
        }
    }

    /* ---------------- Main sections ---------------- */

    private void renderContent() {
        content.removeAllViews();
        PlannerData.Event event = active();
        if (event == null) {
            content.addView(emptyCard("Add a celebration with the + button to start planning."));
            return;
        }
        switch (currentTab) {
            case "guests": renderGuests(event); break;
            case "budget": renderBudget(event); break;
            case "family": renderFamily(event); break;
            default: renderChecklist(event); break;
        }
    }

    private void renderChecklist(final PlannerData.Event event) {
        LinearLayout card = card();
        card.addView(label("Preparation checklist", 17, INK, true));
        card.addView(label("Tick things off as the family gets them done.", 12, MUTED, false));

        int done = 0;
        for (PlannerData.Task task : event.tasks) if (task.done) done++;
        int percent = event.tasks.isEmpty() ? 0 : Math.round(done * 100f / event.tasks.size());
        TextView progressText = label(done + " of " + event.tasks.size() + " done", 12, PRIMARY, true);
        progressText.setPadding(0, dp(12), 0, dp(6));
        card.addView(progressText);
        card.addView(progressBar(percent, PRIMARY));

        LinearLayout filters = row();
        filters.addView(chip("All (" + event.tasks.size() + ")", "all", v -> {
            currentFilter = "all";
            renderContent();
        }));
        for (int i = 0; i < CATEGORY_IDS.length; i++) {
            final String id = CATEGORY_IDS[i];
            int count = 0;
            for (PlannerData.Task task : event.tasks) if (id.equals(task.category)) count++;
            filters.addView(chip(CATEGORY_LABELS[i] + " (" + count + ")", id, v -> {
                currentFilter = id;
                renderContent();
            }));
        }
        card.addView(filters);

        int openCount = 0;
        for (PlannerData.Task task : event.tasks) if (!task.done) openCount++;
        LinearLayout statusFilters = row();
        statusFilters.addView(statusChip("All (" + event.tasks.size() + ")", "all", v -> {
            currentStatus = "all";
            renderContent();
        }));
        statusFilters.addView(statusChip("To do (" + openCount + ")", "open", v -> {
            currentStatus = "open";
            renderContent();
        }));
        statusFilters.addView(statusChip("Done (" + (event.tasks.size() - openCount) + ")", "done", v -> {
            currentStatus = "done";
            renderContent();
        }));
        card.addView(statusFilters);

        Button addTask = button("+ Add task", v -> showTaskDialog(event, null));
        primaryStyle(addTask);
        LinearLayout.LayoutParams addLp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        addLp.setMargins(0, dp(12), 0, dp(8));
        addTask.setLayoutParams(addLp);
        card.addView(addTask);

        List<PlannerData.Task> sorted = new ArrayList<>(event.tasks);
        Collections.sort(sorted, new Comparator<PlannerData.Task>() {
            @Override
            public int compare(PlannerData.Task a, PlannerData.Task b) {
                if (a.done != b.done) return a.done ? 1 : -1;
                String da = a.due == null || a.due.isEmpty() ? "9999" : a.due;
                String db = b.due == null || b.due.isEmpty() ? "9999" : b.due;
                return da.compareTo(db);
            }
        });

        List<PlannerData.Task> visible = new ArrayList<>();
        for (PlannerData.Task task : sorted) {
            if (!"all".equals(currentFilter) && !currentFilter.equals(task.category)) continue;
            if ("open".equals(currentStatus) && task.done) continue;
            if ("done".equals(currentStatus) && !task.done) continue;
            visible.add(task);
        }
        for (final PlannerData.Task task : visible) {
            card.addView(taskRow(event, task));
        }
        if (visible.isEmpty()) {
            card.addView(label("No tasks match these filters. Add one or change the filters.", 13, MUTED, false));
        }
        content.addView(card);
    }

    private View taskRow(final PlannerData.Event event, final PlannerData.Task task) {
        LinearLayout row = row();
        roundedBg(row, task.done ? Color.parseColor("#FAF8F9") : Color.WHITE, LINE, dp(10));
        row.setPadding(dp(10), dp(10), dp(6), dp(10));
        LinearLayout.LayoutParams rowLp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        rowLp.setMargins(0, dp(6), 0, 0);
        row.setLayoutParams(rowLp);

        CheckBox check = new CheckBox(this);
        check.setChecked(task.done);
        check.setOnCheckedChangeListener((button, checked) -> {
            task.done = checked;
            Store.save(this, data);
            render();
        });
        row.addView(check);

        LinearLayout body = col();
        body.setLayoutParams(new LinearLayout.LayoutParams(0,
                ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        TextView title = label(task.title, 14, task.done ? MUTED : INK, true);
        if (task.done) title.setPaintFlags(title.getPaintFlags() | Paint.STRIKE_THRU_TEXT_FLAG);
        body.addView(title);

        StringBuilder meta = new StringBuilder(categoryLabel(task.category));
        meta.append("   |   ").append(event.memberName(task.assignedTo));
        if (task.due != null && !task.due.isEmpty()) {
            meta.append("   |   ").append(shortDate(task.due));
            if (!task.done && task.due.compareTo(todayString()) < 0) meta.append(" (overdue)");
        }
        body.addView(label(meta.toString(), 11, MUTED, false));
        row.addView(body);

        LinearLayout actions = row();
        actions.addView(smallActionButton("Edit", v -> showTaskDialog(event, task)));
        actions.addView(deleteButton(v -> {
            event.tasks.remove(task);
            Store.save(this, data);
            render();
        }));
        row.addView(actions);
        return row;
    }

    private void renderGuests(final PlannerData.Event event) {
        LinearLayout card = card();
        card.addView(label("Guest list", 17, INK, true));
        card.addView(label("Track who is invited and who has confirmed.", 12, MUTED, false));

        int invited = 0, confirmed = 0, declined = 0;
        for (PlannerData.Guest guest : event.guests) {
            if ("Confirmed".equals(guest.status)) confirmed++;
            else if ("Declined".equals(guest.status)) declined++;
            else invited++;
        }
        LinearLayout pills = row();
        pills.addView(pill(invited + " Invited", MUTED));
        pills.addView(spacer(dp(6)));
        pills.addView(pill(confirmed + " Confirmed", GREEN));
        pills.addView(spacer(dp(6)));
        pills.addView(pill(declined + " Declined", Color.parseColor("#B13C3C")));
        card.addView(pills);

        Button add = button("+ Add guest", v -> showGuestDialog(event));
        primaryStyle(add);
        LinearLayout.LayoutParams addLp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        addLp.setMargins(0, dp(12), 0, dp(6));
        add.setLayoutParams(addLp);
        card.addView(add);

        for (final PlannerData.Guest guest : event.guests) {
            LinearLayout row = row();
            roundedBg(row, Color.WHITE, LINE, dp(10));
            row.setPadding(dp(10), dp(10), dp(6), dp(10));
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            lp.setMargins(0, dp(6), 0, 0);
            row.setLayoutParams(lp);

            LinearLayout info = col();
            info.setLayoutParams(new LinearLayout.LayoutParams(0,
                    ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
            info.addView(label(guest.name, 14, INK, true));
            info.addView(label(guest.group == null || guest.group.isEmpty() ? "No group" : guest.group, 11, MUTED, false));
            row.addView(info);

            Spinner status = spinner(RSVP_STATUSES, guest.status);
            int index = 0;
            for (int i = 0; i < RSVP_STATUSES.length; i++) {
                if (RSVP_STATUSES[i].equals(guest.status)) index = i;
            }
            status.setSelection(index);
            status.setOnItemSelectedListener(new AdapterView.OnItemSelectedListener() {
                @Override
                public void onItemSelected(AdapterView<?> parent, View view, int position, long id) {
                    guest.status = RSVP_STATUSES[position];
                    Store.save(MainActivity.this, data);
                    render();
                }

                @Override
                public void onNothingSelected(AdapterView<?> parent) { }
            });
            LinearLayout.LayoutParams statusLp = new LinearLayout.LayoutParams(
                    dp(110), ViewGroup.LayoutParams.WRAP_CONTENT);
            status.setLayoutParams(statusLp);
            row.addView(status);

            row.addView(deleteButton(v -> {
                event.guests.remove(guest);
                Store.save(this, data);
                render();
            }));
            card.addView(row);
        }
        if (event.guests.isEmpty()) card.addView(label("No guests added yet.", 13, MUTED, false));
        content.addView(card);
    }

    private void renderBudget(final PlannerData.Event event) {
        LinearLayout card = card();
        card.addView(label("Shared budget", 17, INK, true));
        card.addView(label("One budget everyone can see and update.", 12, MUTED, false));

        EditText budgetField = edit("Total budget in rupees", InputType.TYPE_CLASS_NUMBER,
                String.valueOf(event.budget));
        LinearLayout budgetRow = row();
        budgetField.setLayoutParams(new LinearLayout.LayoutParams(0,
                ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        budgetRow.addView(budgetField);
        budgetRow.addView(spacer(dp(8)));
        Button saveBudget = button("Save", v -> {
            String raw = budgetField.getText().toString().trim();
            event.budget = raw.isEmpty() ? 0 : parseAmount(raw);
            Store.save(this, data);
            render();
        });
        primaryStyle(saveBudget);
        budgetRow.addView(saveBudget);
        card.addView(budgetRow);

        int spent = 0;
        for (PlannerData.Expense expense : event.expenses) spent += expense.amount;
        int left = event.budget - spent;
        LinearLayout numbers = row();
        TextView spentView = label("Spent  " + money(spent), 14, INK, true);
        TextView leftView = label("Remaining  " + money(left), 14, left < 0 ? Color.parseColor("#B13C3C") : GREEN, true);
        spentView.setLayoutParams(new LinearLayout.LayoutParams(0,
                ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        leftView.setLayoutParams(new LinearLayout.LayoutParams(0,
                ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        leftView.setPadding(dp(8), 0, 0, 0);
        numbers.addView(spentView);
        numbers.addView(leftView);
        numbers.setPadding(0, dp(14), 0, dp(6));
        card.addView(numbers);
        card.addView(progressBar(event.budget <= 0 ? 0 :
                Math.min(100, Math.round(spent * 100f / event.budget)), ACCENT));
        card.addView(label(left < 0 ? money(-left) + " over budget - time to rethink a few expenses."
                        : money(left) + " still available for the celebration.",
                12, left < 0 ? Color.parseColor("#B13C3C") : MUTED, false));

        Map<String, Integer> groups = new LinkedHashMap<>();
        for (PlannerData.Expense expense : event.expenses) {
            String key = expense.category == null || expense.category.isEmpty() ? "Other" : expense.category;
            Integer previous = groups.get(key);
            groups.put(key, (previous == null ? 0 : previous) + expense.amount);
        }
        List<Map.Entry<String, Integer>> breakdown = new ArrayList<>(groups.entrySet());
        Collections.sort(breakdown, (a, b) -> Integer.compare(b.getValue(), a.getValue()));
        if (!breakdown.isEmpty()) {
            TextView breakdownTitle = label("Where the money goes", 12, MUTED, true);
            breakdownTitle.setPadding(0, dp(16), 0, dp(6));
            card.addView(breakdownTitle);
            int[] colors = {
                    Color.parseColor("#D97A16"), Color.parseColor("#8F2247"),
                    Color.parseColor("#7956A8"), Color.parseColor("#3C6FA8"),
                    Color.parseColor("#2F805E"), Color.parseColor("#B0856B")
            };
            for (int i = 0; i < breakdown.size(); i++) {
                Map.Entry<String, Integer> entry = breakdown.get(i);
                LinearLayout row = row();
                TextView category = label(entry.getKey(), 12, INK, false);
                category.setLayoutParams(new LinearLayout.LayoutParams(0,
                        ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
                row.addView(category);
                row.addView(label(money(entry.getValue()), 12, INK, true));
                card.addView(row);
                card.addView(progressBar(spent <= 0 ? 0 :
                        Math.round(entry.getValue() * 100f / spent), colors[i % colors.length], 6));
            }
        }

        Button add = button("+ Add expense", v -> showExpenseDialog(event));
        primaryStyle(add);
        LinearLayout.LayoutParams addLp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        addLp.setMargins(0, dp(14), 0, dp(6));
        add.setLayoutParams(addLp);
        card.addView(add);

        for (final PlannerData.Expense expense : event.expenses) {
            LinearLayout row = row();
            roundedBg(row, Color.WHITE, LINE, dp(10));
            row.setPadding(dp(10), dp(10), dp(6), dp(10));
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            lp.setMargins(0, dp(6), 0, 0);
            row.setLayoutParams(lp);

            LinearLayout info = col();
            info.setLayoutParams(new LinearLayout.LayoutParams(0,
                    ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
            info.addView(label(expense.title, 14, INK, true));
            info.addView(label(expense.category + "  |  Paid by " + event.memberName(expense.paidBy), 11, MUTED, false));
            row.addView(info);
            row.addView(label(money(expense.amount), 14, INK, true));
            row.addView(deleteButton(v -> {
                event.expenses.remove(expense);
                Store.save(this, data);
                render();
            }));
            card.addView(row);
        }
        if (event.expenses.isEmpty()) card.addView(label("No expenses recorded yet.", 13, MUTED, false));
        content.addView(card);
    }

    private void renderFamily(final PlannerData.Event event) {
        LinearLayout card = card();
        card.addView(label("Family members", 17, INK, true));
        card.addView(label("Add the people helping out, then assign tasks to them.", 12, MUTED, false));

        Button add = button("+ Add member", v -> showMemberDialog(event));
        primaryStyle(add);
        LinearLayout.LayoutParams addLp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        addLp.setMargins(0, dp(12), 0, dp(6));
        add.setLayoutParams(addLp);
        card.addView(add);

        for (final PlannerData.Member member : event.members) {
            int assigned = 0, finished = 0;
            for (PlannerData.Task task : event.tasks) {
                if (member.id.equals(task.assignedTo)) {
                    assigned++;
                    if (task.done) finished++;
                }
            }
            LinearLayout row = row();
            roundedBg(row, Color.WHITE, LINE, dp(10));
            row.setPadding(dp(12), dp(12), dp(6), dp(12));
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            lp.setMargins(0, dp(6), 0, 0);
            row.setLayoutParams(lp);

            LinearLayout info = col();
            info.setLayoutParams(new LinearLayout.LayoutParams(0,
                    ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
            info.addView(label(member.name, 14, INK, true));
            info.addView(label(assigned + " tasks assigned" + (assigned > 0 ? "  |  " + finished + " done" : ""),
                    11, MUTED, false));
            row.addView(info);
            row.addView(deleteButton(v -> confirm("Remove " + member.name + "? Their tasks will become unassigned.", () -> {
                event.members.remove(member);
                for (PlannerData.Task task : event.tasks) {
                    if (member.id.equals(task.assignedTo)) task.assignedTo = "";
                }
                Store.save(this, data);
                render();
            })));
            card.addView(row);
        }
        if (event.members.isEmpty()) card.addView(label("No family members added yet.", 13, MUTED, false));
        content.addView(card);
    }

    /* ---------------- Dialogs ---------------- */

    private void showEventDialog(final PlannerData.Event existing) {
        LinearLayout box = col();
        EditText name = edit("Celebration name", InputType.TYPE_CLASS_TEXT,
                existing == null ? "" : existing.name);
        Spinner type = spinner(OCCASIONS, existing == null ? "Pongal" : existing.type);
        EditText date = edit("Date (YYYY-MM-DD)", InputType.TYPE_CLASS_DATETIME,
                existing == null ? "" : existing.date);
        EditText budget = edit("Budget in rupees", InputType.TYPE_CLASS_NUMBER,
                existing == null ? "0" : String.valueOf(existing.budget));
        box.addView(editLabel("Name")); box.addView(name);
        box.addView(editLabel("Occasion")); box.addView(type);
        box.addView(editLabel("Date")); box.addView(date);
        box.addView(editLabel("Budget")); box.addView(budget);

        new AlertDialog.Builder(this)
                .setTitle(existing == null ? "New celebration" : "Edit celebration")
                .setView(box)
                .setNegativeButton("Cancel", null)
                .setPositiveButton(existing == null ? "Add" : "Save", (dialog, which) -> {
                    String nameValue = name.getText().toString().trim();
                    String dateValue = date.getText().toString().trim();
                    if (nameValue.isEmpty()) { toast("Please enter a name"); return; }
                    if (!dateValue.isEmpty() && !validDate(dateValue)) { toast("Use YYYY-MM-DD for the date"); return; }
                    if (existing != null) {
                        existing.name = nameValue;
                        existing.type = (String) type.getSelectedItem();
                        existing.date = dateValue;
                        existing.budget = parseAmount(budget.getText().toString());
                    } else {
                        PlannerData.Event created = new PlannerData.Event();
                        created.id = PlannerData.newId();
                        created.name = nameValue;
                        created.type = (String) type.getSelectedItem();
                        created.date = dateValue;
                        created.budget = parseAmount(budget.getText().toString());
                        data.events.add(created);
                        data.activeId = created.id;
                        currentFilter = "all";
                        currentStatus = "all";
                    }
                    Store.save(this, data);
                    render();
                })
                .show();
    }

    private void showTaskDialog(final PlannerData.Event event, final PlannerData.Task existing) {
        LinearLayout box = col();

        String initialTitle = existing == null ? "" : existing.title;
        String initialDue = existing == null || existing.due == null ? "" : existing.due;
        String initialCategoryId = existing == null ? CATEGORY_IDS[0] : existing.category;
        String initialCategory = CATEGORY_LABELS[0];
        for (int i = 0; i < CATEGORY_IDS.length; i++) {
            if (CATEGORY_IDS[i].equals(initialCategoryId)) initialCategory = CATEGORY_LABELS[i];
        }
        String initialAssignee = existing == null ? "Unassigned" : event.memberName(existing.assignedTo);

        EditText title = edit("Task name", InputType.TYPE_CLASS_TEXT, initialTitle);
        Spinner category = spinner(CATEGORY_LABELS, initialCategory);

        List<String> choices = new ArrayList<>();
        choices.add("Unassigned");
        for (PlannerData.Member member : event.members) choices.add(member.name);
        if (!choices.contains(initialAssignee)) initialAssignee = "Unassigned";
        Spinner assignee = spinner(choices.toArray(new String[0]), initialAssignee);
        EditText due = edit("Due date (YYYY-MM-DD, optional)", InputType.TYPE_CLASS_DATETIME, initialDue);
        box.addView(editLabel("Task")); box.addView(title);
        box.addView(editLabel("Category")); box.addView(category);
        box.addView(editLabel("Assign to")); box.addView(assignee);
        box.addView(editLabel("Due date")); box.addView(due);

        new AlertDialog.Builder(this)
                .setTitle(existing == null ? "Add task" : "Edit task")
                .setView(box)
                .setNegativeButton("Cancel", null)
                .setPositiveButton(existing == null ? "Add" : "Save", (dialog, which) -> {
                    String value = title.getText().toString().trim();
                    String dateValue = due.getText().toString().trim();
                    if (value.isEmpty()) { toast("Please enter a task"); return; }
                    if (!dateValue.isEmpty() && !validDate(dateValue)) { toast("Use YYYY-MM-DD for the date"); return; }
                    String selected = (String) assignee.getSelectedItem();
                    String assigneeId = "";
                    for (PlannerData.Member member : event.members) {
                        if (member.name.equals(selected)) { assigneeId = member.id; break; }
                    }
                    int categoryIndex = 0;
                    for (int i = 0; i < CATEGORY_LABELS.length; i++) {
                        if (CATEGORY_LABELS[i].equals(selectedCategory(category))) categoryIndex = i;
                    }
                    if (existing == null) {
                        event.tasks.add(new PlannerData.Task(PlannerData.newId(), value,
                                CATEGORY_IDS[categoryIndex], assigneeId, dateValue, false));
                    } else {
                        existing.title = value;
                        existing.category = CATEGORY_IDS[categoryIndex];
                        existing.assignedTo = assigneeId;
                        existing.due = dateValue;
                    }
                    currentFilter = "all";
                    currentStatus = "all";
                    Store.save(this, data);
                    render();
                })
                .show();
    }

    private String selectedCategory(Spinner spinner) {
        Object item = spinner.getSelectedItem();
        return item == null ? CATEGORY_LABELS[0] : item.toString();
    }

    private void showGuestDialog(final PlannerData.Event event) {
        LinearLayout box = col();
        EditText name = edit("Guest name", InputType.TYPE_CLASS_TEXT, "");
        EditText group = edit("Group (e.g. Relatives)", InputType.TYPE_CLASS_TEXT, "");
        Spinner status = spinner(RSVP_STATUSES, "Invited");
        box.addView(editLabel("Name")); box.addView(name);
        box.addView(editLabel("Group")); box.addView(group);
        box.addView(editLabel("RSVP")); box.addView(status);

        new AlertDialog.Builder(this)
                .setTitle("Add guest")
                .setView(box)
                .setNegativeButton("Cancel", null)
                .setPositiveButton("Add", (dialog, which) -> {
                    String value = name.getText().toString().trim();
                    if (value.isEmpty()) { toast("Please enter a name"); return; }
                    event.guests.add(new PlannerData.Guest(PlannerData.newId(), value,
                            group.getText().toString().trim(), (String) status.getSelectedItem()));
                    Store.save(this, data);
                    render();
                })
                .show();
    }

    private void showExpenseDialog(final PlannerData.Event event) {
        LinearLayout box = col();
        EditText title = edit("What was purchased?", InputType.TYPE_CLASS_TEXT, "");
        EditText amount = edit("Amount in rupees", InputType.TYPE_CLASS_NUMBER, "");
        Spinner category = spinner(EXPENSE_CATEGORIES, EXPENSE_CATEGORIES[0]);
        List<String> payers = new ArrayList<>();
        for (PlannerData.Member member : event.members) payers.add(member.name);
        if (payers.isEmpty()) payers.add("Unknown");
        Spinner paidBy = spinner(payers.toArray(new String[0]), payers.get(0));
        box.addView(editLabel("Expense")); box.addView(title);
        box.addView(editLabel("Amount")); box.addView(amount);
        box.addView(editLabel("Category")); box.addView(category);
        box.addView(editLabel("Paid by")); box.addView(paidBy);

        new AlertDialog.Builder(this)
                .setTitle("Add expense")
                .setView(box)
                .setNegativeButton("Cancel", null)
                .setPositiveButton("Add", (dialog, which) -> {
                    String value = title.getText().toString().trim();
                    String rawAmount = amount.getText().toString().trim();
                    if (value.isEmpty()) { toast("Please describe the expense"); return; }
                    if (rawAmount.isEmpty()) { toast("Please enter an amount"); return; }
                    String payer = (String) paidBy.getSelectedItem();
                    String payerId = "";
                    for (PlannerData.Member member : event.members) {
                        if (member.name.equals(payer)) { payerId = member.id; break; }
                    }
                    event.expenses.add(new PlannerData.Expense(PlannerData.newId(), value,
                            parseAmount(rawAmount), (String) category.getSelectedItem(), payerId));
                    Store.save(this, data);
                    render();
                })
                .show();
    }

    private void showMemberDialog(final PlannerData.Event event) {
        LinearLayout box = col();
        EditText name = edit("Family member name", InputType.TYPE_CLASS_TEXT, "");
        box.addView(name);
        new AlertDialog.Builder(this)
                .setTitle("Add family member")
                .setView(box)
                .setNegativeButton("Cancel", null)
                .setPositiveButton("Add", (dialog, which) -> {
                    String value = name.getText().toString().trim();
                    if (value.isEmpty()) { toast("Please enter a name"); return; }
                    event.members.add(new PlannerData.Member(PlannerData.newId(), value));
                    Store.save(this, data);
                    render();
                })
                .show();
    }

    private void confirm(String message, Runnable action) {
        new AlertDialog.Builder(this)
                .setTitle("Please confirm")
                .setMessage(message)
                .setNegativeButton("Cancel", null)
                .setPositiveButton("Delete", (dialog, which) -> action.run())
                .show();
    }

    /* ---------------- Small view helpers ---------------- */

    private LinearLayout col() {
        LinearLayout layout = new LinearLayout(this);
        layout.setOrientation(LinearLayout.VERTICAL);
        return layout;
    }

    private LinearLayout row() {
        LinearLayout layout = new LinearLayout(this);
        layout.setOrientation(LinearLayout.HORIZONTAL);
        return layout;
    }

    private View spacer(int pixels) {
        View view = new View(this);
        view.setLayoutParams(new LinearLayout.LayoutParams(pixels, 1));
        return view;
    }

    private TextView label(String value, float sp, int color, boolean bold) {
        TextView view = new TextView(this);
        view.setText(value);
        view.setTextSize(sp);
        view.setTextColor(color);
        view.setTypeface(null, bold ? Typeface.BOLD : Typeface.NORMAL);
        return view;
    }

    private TextView editLabel(String value) {
        TextView view = label(value, 12, MUTED, true);
        view.setPadding(0, dp(10), 0, dp(2));
        return view;
    }

    private Button button(String value, View.OnClickListener listener) {
        Button view = new Button(this);
        view.setText(value);
        view.setTextSize(12);
        view.setAllCaps(false);
        view.setMinWidth(0);
        view.setMinHeight(0);
        view.setPadding(dp(12), dp(8), dp(12), dp(8));
        roundedBg(view, Color.WHITE, LINE, dp(10));
        view.setTextColor(INK);
        view.setOnClickListener(listener);
        return view;
    }

    private void primaryStyle(Button view) {
        roundedBg(view, PRIMARY, PRIMARY, dp(10));
        view.setTextColor(Color.WHITE);
    }

    private Button chip(String value, final String filter, View.OnClickListener listener) {
        Button view = button(value, listener);
        if (filter.equals(currentFilter)) primaryStyle(view);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        lp.setMargins(0, dp(10), dp(6), 0);
        view.setLayoutParams(lp);
        return view;
    }

    private Button statusChip(String value, final String status, View.OnClickListener listener) {
        Button view = button(value, listener);
        if (status.equals(currentStatus)) primaryStyle(view);
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        lp.setMargins(0, dp(6), dp(6), dp(4));
        view.setLayoutParams(lp);
        return view;
    }

    private Button smallActionButton(String value, View.OnClickListener listener) {
        Button view = new Button(this);
        view.setText(value);
        view.setTextSize(11);
        view.setTextColor(PRIMARY);
        view.setBackgroundColor(Color.TRANSPARENT);
        view.setMinWidth(0);
        view.setMinHeight(0);
        view.setPadding(dp(8), dp(6), dp(4), dp(6));
        view.setOnClickListener(listener);
        return view;
    }

    private Button deleteButton(View.OnClickListener listener) {
        Button view = new Button(this);
        view.setText("×");
        view.setTextSize(19);
        view.setTextColor(Color.parseColor("#B13C3C"));
        view.setBackgroundColor(Color.TRANSPARENT);
        view.setMinWidth(0);
        view.setMinHeight(0);
        view.setPadding(dp(8), 0, dp(4), 0);
        view.setOnClickListener(listener);
        return view;
    }

    private TextView pill(String value, int color) {
        TextView view = label(value, 11, color, true);
        roundedBg(view, Color.parseColor("#F6F1F3"), Color.TRANSPARENT, dp(10));
        view.setPadding(dp(10), dp(5), dp(10), dp(5));
        return view;
    }

    private LinearLayout card() {
        LinearLayout view = col();
        roundedBg(view, Color.WHITE, LINE, dp(16));
        view.setPadding(dp(16), dp(16), dp(16), dp(16));
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        lp.setMargins(0, 0, 0, dp(14));
        view.setLayoutParams(lp);
        return view;
    }

    private LinearLayout statCard(String caption, String value, String note, int color) {
        LinearLayout view = col();
        roundedBg(view, Color.WHITE, LINE, dp(14));
        view.setPadding(dp(14), dp(12), dp(14), dp(12));
        view.setLayoutParams(new LinearLayout.LayoutParams(0,
                ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        view.addView(label(caption, 10, MUTED, true));
        TextView big = label(value, 20, color, true);
        big.setPadding(0, dp(8), 0, dp(2));
        view.addView(big);
        view.addView(label(note, 10, MUTED, false));
        return view;
    }

    private LinearLayout emptyCard(String message) {
        LinearLayout view = card();
        view.addView(label(message, 14, MUTED, false));
        return view;
    }

    private void roundedBg(View view, int fill, int stroke, int radius) {
        GradientDrawable drawable = new GradientDrawable();
        drawable.setColor(fill);
        drawable.setCornerRadius(radius);
        if (stroke != Color.TRANSPARENT) drawable.setStroke(1, stroke);
        view.setBackground(drawable);
    }

    private ProgressBar progressBar(int percent, int color) {
        return progressBar(percent, color, 8);
    }

    private ProgressBar progressBar(int percent, int color, int heightDp) {
        ProgressBar bar = new ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal);
        bar.setMax(100);
        bar.setProgress(Math.max(0, Math.min(100, percent)));
        Drawable drawable = bar.getProgressDrawable();
        if (drawable instanceof LayerDrawable) {
            Drawable progress = ((LayerDrawable) drawable).findDrawableByLayerId(android.R.id.progress);
            if (progress != null) progress.setColorFilter(color, PorterDuff.Mode.SRC_IN);
        }
        bar.setLayoutParams(new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, dp(heightDp)));
        return bar;
    }

    private EditText edit(String hint, int inputType, String value) {
        EditText view = new EditText(this);
        view.setHint(hint);
        view.setText(value);
        view.setInputType(inputType);
        view.setTextSize(14);
        view.setTextColor(INK);
        view.setPadding(dp(10), dp(10), dp(10), dp(10));
        roundedBg(view, Color.WHITE, LINE, dp(10));
        return view;
    }

    private Spinner spinner(String[] items, String selected) {
        Spinner view = new Spinner(this);
        ArrayAdapter<String> adapter = new ArrayAdapter<>(this,
                android.R.layout.simple_spinner_item, items);
        adapter.setDropDownViewResource(android.R.layout.simple_spinner_dropdown_item);
        view.setAdapter(adapter);
        if (selected != null) {
            for (int i = 0; i < items.length; i++) {
                if (items[i].equals(selected)) { view.setSelection(i); break; }
            }
        }
        return view;
    }

    private Spinner spinner(List<String> items, String selected) {
        return spinner(items.toArray(new String[0]), selected);
    }

    private void toast(String message) {
        Toast.makeText(this, message, Toast.LENGTH_SHORT).show();
    }

    /* ---------------- Dates and money ---------------- */

    private int dp(float value) {
        return Math.round(value * getResources().getDisplayMetrics().density);
    }

    private String todayString() {
        return new SimpleDateFormat("yyyy-MM-dd", Locale.ENGLISH).format(Calendar.getInstance().getTime());
    }

    private boolean validDate(String value) {
        try {
            SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd", Locale.ENGLISH);
            format.setLenient(false);
            format.parse(value);
            return value.length() == 10;
        } catch (ParseException e) {
            return false;
        }
    }

    private String shortDate(String value) {
        if (value == null || value.isEmpty()) return "No date";
        try {
            SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd", Locale.ENGLISH);
            format.setLenient(false);
            return new SimpleDateFormat("d MMM yyyy", Locale.ENGLISH).format(format.parse(value));
        } catch (ParseException e) {
            return value;
        }
    }

    private String eventMeta(PlannerData.Event event) {
        if (event == null) return "Use + New event to start planning.";
        String base = shortDate(event.date);
        if (event.date == null || event.date.isEmpty() || !validDate(event.date)) return base;
        try {
            SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd", Locale.ENGLISH);
            Calendar target = Calendar.getInstance();
            target.setTime(format.parse(event.date));
            target.set(Calendar.HOUR_OF_DAY, 0);
            target.set(Calendar.MINUTE, 0);
            target.set(Calendar.SECOND, 0);
            target.set(Calendar.MILLISECOND, 0);
            Calendar now = Calendar.getInstance();
            now.set(Calendar.HOUR_OF_DAY, 0);
            now.set(Calendar.MINUTE, 0);
            now.set(Calendar.SECOND, 0);
            now.set(Calendar.MILLISECOND, 0);
            long days = Math.round((target.getTimeInMillis() - now.getTimeInMillis()) / 86400000.0);
            if (days > 0) return base + "  |  " + days + " day" + (days == 1 ? "" : "s") + " to go";
            if (days == 0) return base + "  |  Today!";
            return base + "  |  Date has passed";
        } catch (ParseException e) {
            return base;
        }
    }

    private int parseAmount(String value) {
        try {
            return Math.max(0, Integer.parseInt(value.trim()));
        } catch (Exception e) {
            return 0;
        }
    }

    private String money(int value) {
        return "Rs " + String.format(Locale.ENGLISH, "%,d", value);
    }

    private String categoryLabel(String id) {
        for (int i = 0; i < CATEGORY_IDS.length; i++) {
            if (CATEGORY_IDS[i].equals(id)) return CATEGORY_LABELS[i];
        }
        return "Other";
    }
}
