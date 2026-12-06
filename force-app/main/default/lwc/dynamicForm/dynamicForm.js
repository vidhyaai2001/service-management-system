import { LightningElement } from 'lwc';

export default class DynamicForm extends LightningElement {

      employeeType = '';

    employeeTypeOptions = [
        { label: 'Developer', value: 'Developer' },
        { label: 'Manager', value: 'Manager' }
    ];

    showDeveloperField = false;
    showManagerField = false;

    handleTypeChange(event) {
        this.employeeType = event.detail.value;

        this.showDeveloperField =
            this.employeeType === 'Developer';

        this.showManagerField =
            this.employeeType === 'Manager';
    }
}