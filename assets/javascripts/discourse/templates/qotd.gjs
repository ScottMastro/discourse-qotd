import { fn } from "@ember/helper";
import DButton from "discourse/components/d-button";
import { eq } from "discourse/truth-helpers";
import { i18n } from "discourse-i18n";
import QotdEntryRow from "../components/qotd-entry-row";
import QotdSettings from "../components/qotd-settings";
import QotdTemplateEditor from "../components/qotd-template-editor";

export default <template>
  <div class="qotd-page">
    <h1>{{i18n "qotd.title"}}</h1>

    <QotdTemplateEditor
      @template={{@controller.template}}
      @titleTemplate={{@controller.titleTemplate}}
      @canEdit={{@controller.canEditTemplate}}
      @onSave={{@controller.saveTemplate}}
    />

    <QotdSettings
      @settings={{@controller.settings}}
      @canEdit={{@controller.canEditTemplate}}
    />

    <div class="qotd-toolbar">
      <DButton
        @action={{@controller.openNewEntry}}
        @icon="plus"
        @label="qotd.new_entry"
      />
      <DButton
        @action={{@controller.askAi}}
        @icon="wand-magic-sparkles"
        @label="qotd.ask_ai"
      />
    </div>

    <table class="qotd-table">
      <thead>
        <tr>
          <th>{{i18n "qotd.columns.status"}}</th>
          <th>{{i18n "qotd.columns.date"}}</th>
          <th>{{i18n "qotd.columns.title"}}</th>
          <th></th>
          <th></th>
        </tr>
      </thead>
      <tbody>
        {{#each @controller.entries as |entry index|}}
          <QotdEntryRow
            @entry={{entry}}
            @index={{index}}
            @total={{@controller.entries.length}}
            @postTime={{@controller.settings.post_time}}
            @expanded={{eq @controller.expandedId entry.id}}
            @onToggle={{fn @controller.toggleRow entry.id}}
            @onSave={{fn @controller.saveEntry entry}}
            @onDelete={{fn @controller.deleteEntry entry}}
            @onFireNow={{fn @controller.fireNow entry}}
            @onReorder={{fn @controller.reorder entry}}
          />
        {{/each}}
      </tbody>
    </table>
  </div>
</template>
