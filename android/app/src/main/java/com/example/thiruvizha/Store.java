package com.example.thiruvizha;

import android.content.Context;
import android.content.SharedPreferences;

import org.json.JSONException;

/** SharedPreferences-backed store; no account, network or database required. */
final class Store {
    private static final String PREFS = "thiruvizha_prefs";
    private static final String KEY_DATA = "planner_data_v1";

    private Store() { }

    static PlannerData.AppData load(Context context) {
        SharedPreferences prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        String raw = prefs.getString(KEY_DATA, null);
        if (raw != null) {
            try {
                PlannerData.AppData data = PlannerData.fromJson(raw);
                boolean found = false;
                for (PlannerData.Event event : data.events) {
                    if (event.id.equals(data.activeId)) found = true;
                }
                if (!found) data.activeId = data.events.isEmpty() ? null : data.events.get(0).id;
                return data;
            } catch (JSONException ignored) {
                // Corrupt data: fall back to the sample plan.
            }
        }
        return PlannerData.seed();
    }

    static void save(Context context, PlannerData.AppData data) {
        try {
            String raw = PlannerData.toJson(data);
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                    .edit()
                    .putString(KEY_DATA, raw)
                    .apply();
        } catch (JSONException ignored) {
            // Nothing else we can do; the in-memory plan still works.
        }
    }
}
