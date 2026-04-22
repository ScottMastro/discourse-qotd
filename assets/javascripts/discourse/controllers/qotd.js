import { tracked } from "@glimmer/tracking";
import Controller from "@ember/controller";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { ajax } from "discourse/lib/ajax";
import { popupAjaxError } from "discourse/lib/ajax-error";
import QotdAiSuggestModal from "../components/qotd-ai-suggest-modal";
import QotdNewEntryModal from "../components/qotd-new-entry-modal";

export default class QotdController extends Controller {
  @service modal;
  @service dialog;

  @tracked expandedId = null;
  @tracked entries = [];
  @tracked template = "";
  @tracked titleTemplate = "";
  @tracked settings = {};
  @tracked canEditTemplate = false;

  @action
  hydrate(model) {
    this.entries = model.entries ?? [];
    this.template = model.template ?? "";
    this.titleTemplate = model.title_template ?? "";
    this.settings = model.settings ?? {};
    this.canEditTemplate = !!model.can_edit_template;
  }

  @action
  toggleRow(id) {
    this.expandedId = this.expandedId === id ? null : id;
  }

  @action
  async saveTemplate({ template, title_template }) {
    try {
      await ajax("/qotd/template", {
        type: "PUT",
        data: { template, title_template },
      });
      this.template = template;
      this.titleTemplate = title_template;
    } catch (e) {
      popupAjaxError(e);
    }
  }

  async _persistEntry(preset = {}) {
    try {
      const entry = await ajax("/qotd/entries", {
        type: "POST",
        data: { entry: preset },
      });
      this.entries = [...this.entries, entry].sort((a, b) =>
        a.scheduled_on.localeCompare(b.scheduled_on)
      );
      this.expandedId = entry.id;
    } catch (e) {
      popupAjaxError(e);
    }
  }

  @action
  openNewEntry(preset = {}) {
    this.modal.show(QotdNewEntryModal, {
      model: {
        preset,
        onSave: (data) => this._persistEntry(data),
      },
    });
  }

  @action
  async saveEntry(entry, patch) {
    try {
      const updated = await ajax(`/qotd/entries/${entry.id}`, {
        type: "PUT",
        data: { entry: patch },
      });
      this.entries = this.entries.map((e) =>
        e.id === updated.id ? updated : e
      );
    } catch (e) {
      popupAjaxError(e);
    }
  }

  @action
  async deleteEntry(entry) {
    const ok = await this.dialog.yesNoConfirm({
      message: `Delete entry for ${entry.scheduled_on}?`,
    });
    if (!ok) {
      return;
    }
    try {
      await ajax(`/qotd/entries/${entry.id}`, { type: "DELETE" });
      this.entries = this.entries.filter((e) => e.id !== entry.id);
    } catch (e) {
      popupAjaxError(e);
    }
  }

  @action
  async fireNow(entry) {
    const ok = await this.dialog.yesNoConfirm({
      message: `Publish "${entry.question}" now?`,
    });
    if (!ok) {
      return;
    }
    try {
      const res = await ajax(`/qotd/entries/${entry.id}/fire_now`, {
        type: "POST",
      });
      this.entries = this.entries.map((e) =>
        e.id === entry.id
          ? { ...e, status: "published", published_topic_id: res.topic_id }
          : e
      );
    } catch (e) {
      popupAjaxError(e);
    }
  }

  @action
  async reorder(entry, newPosition) {
    try {
      await ajax(`/qotd/entries/${entry.id}/reorder`, {
        type: "PUT",
        data: { new_position: newPosition },
      });
      const fresh = await ajax("/qotd/list.json");
      this.entries = fresh.entries;
    } catch (e) {
      popupAjaxError(e);
    }
  }

  @action
  askAi() {
    this.modal.show(QotdAiSuggestModal);
  }
}
