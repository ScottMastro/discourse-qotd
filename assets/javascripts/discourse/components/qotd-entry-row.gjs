import Component from "@glimmer/component";
import { concat } from "@ember/helper";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import DButton from "discourse/components/d-button";
import { eq } from "discourse/truth-helpers";
import { i18n } from "discourse-i18n";
import QotdEntryEdit from "./qotd-entry-edit";

export default class QotdEntryRow extends Component {
  @action
  moveUp() {
    if (this.args.index > 0) {
      this.args.onReorder?.(this.args.index - 1);
    }
  }

  @action
  moveDown() {
    if (this.args.index < this.args.total - 1) {
      this.args.onReorder?.(this.args.index + 1);
    }
  }

  @action
  deleteRow(e) {
    e?.stopPropagation?.();
    this.args.onDelete?.();
  }

  get isFirst() {
    return this.args.index === 0;
  }

  get isLast() {
    return this.args.index === this.args.total - 1;
  }

  get relativeTime() {
    if (this.args.entry.status !== "scheduled") {
      return null;
    }
    const [hh, mm] = (this.args.postTime || "09:00").split(":").map(Number);
    const target = new Date(this.args.entry.scheduled_on + "T00:00:00");
    target.setHours(hh, mm, 0, 0);
    const diffMs = target.getTime() - Date.now();
    if (diffMs <= 0) {
      return "now";
    }
    const mins = Math.round(diffMs / 60000);
    if (mins < 60) {
      return `in ${mins} min`;
    }
    const hours = Math.round(mins / 60);
    if (hours < 24) {
      return `in ${hours} hour${hours === 1 ? "" : "s"}`;
    }
    const days = Math.round(hours / 24);
    return `in ${days} day${days === 1 ? "" : "s"}`;
  }

  <template>
    <tr
      class="qotd-row {{if @expanded 'expanded'}}"
      role="button"
      {{on "click" @onToggle}}
    >
      <td>
        <span class="qotd-status qotd-status-{{@entry.status}}">
          {{i18n (concat "qotd.status." @entry.status)}}
        </span>
      </td>
      <td>
        {{@entry.scheduled_on}}
        {{#if this.relativeTime}}
          <span class="qotd-relative">({{this.relativeTime}})</span>
        {{/if}}
      </td>
      <td class="qotd-question-cell">{{@entry.question}}</td>
      <td class="qotd-reorder">
        <DButton
          @action={{this.moveUp}}
          @icon="arrow-up"
          @disabled={{this.isFirst}}
        />
        <DButton
          @action={{this.moveDown}}
          @icon="arrow-down"
          @disabled={{this.isLast}}
        />
      </td>
      <td class="qotd-delete-cell">
        {{#unless (eq @entry.status "published")}}
          <DButton
            @action={{this.deleteRow}}
            @icon="trash-can"
            class="btn-danger"
          />
        {{/unless}}
      </td>
    </tr>
    {{#if @expanded}}
      <tr class="qotd-row-details">
        <td colspan="5">
          <QotdEntryEdit
            @entry={{@entry}}
            @onSave={{@onSave}}
            @onDelete={{@onDelete}}
            @onFireNow={{@onFireNow}}
          />
        </td>
      </tr>
    {{/if}}
  </template>
}
