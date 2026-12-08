import Component from '@glimmer/component';
import { service } from '@ember/service';
import { query as queryBuilder } from '@warp-drive/legacy/compat/builders';
import { CLASSIFICATION } from 'frontend-organization-portal/models/administrative-unit-classification-code';
import { task } from 'ember-concurrency';
import { trackedTask } from 'reactiveweb/ember-concurrency';
import PowerSelect from 'ember-power-select/components/power-select';

export default class ProvinceOrganizationSelectComponent extends Component {
  @service store;

  loadProvincesTask = task(async () => {
    // Trick used to avoid infinite loop
    // See https://github.com/NullVoxPopuli/ember-resources/issues/340 for more details
    await Promise.resolve();

    const { content: provinces } = await this.store.request(
      queryBuilder('organization', {
        filter: {
          classification: {
            id: CLASSIFICATION.PROVINCE.id,
          },
        },
        sort: 'name',
      }),
    );

    return provinces;
  });

  provinces = trackedTask(this, this.loadProvincesTask);

  <template>
    <div class={{if @error "ember-power-select--error"}}>
      <PowerSelect
        @disabled={{if @disabled true false}}
        @allowClear={{@allowClear}}
        @renderInPlace={{false}}
        @loadingMessage="Aan het laden..."
        @noMatchesMessage="Geen resultaten"
        @searchMessage="Typ om te zoeken"
        @searchField="name"
        @options={{this.provinces.value}}
        @selected={{@selected}}
        @onChange={{@onChange}}
        @triggerId={{@id}}
        as |province|
      >
        {{province.abbName}}
      </PowerSelect>
    </div>
  </template>
}
