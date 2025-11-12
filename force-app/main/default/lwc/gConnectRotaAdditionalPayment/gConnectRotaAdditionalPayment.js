import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import savePaymentAdjustment from '@salesforce/apex/RotaAssignmentController.savePaymentAdjustment';
import validateAdjustment from '@salesforce/apex/RotaAssignmentController.validateAdjustment';
import getDependentPicklistValues from '@salesforce/apex/RotaAssignmentController.getDependentPicklistValues';
import getProductList from '@salesforce/apex/RotaAssignmentController.getProductList';

import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';

export default class GConnectRotaAdditionalPayment extends LightningElement {
    @track crossIcon = `${HEADER_ICONS}/HeaderIcons/CrossIcon.png`;

    @api driverId;
    @api paymentType;
    @api mainContractorId;
    @api weekStartDate;
    @api weekEndDate;
    @api endUserId;
    @api depotId;
    @api paymentRecord;

    @track isLoading = false;


    @track form = {
        type: null,
        product: null,
        amount: null,
        note: null
    };
    resetForm() {
        this.form = {
            type: null,
            product: null,
            amount: null,
            note: null
        };
        this.productOptions = [];
    }

    @track typeOptions = [];        // controlling picklist
    @track productOptions = [];     // dependent picklist
    @track dependentMap = {};       // stores Type -> [Products]

    connectedCallback() {
        this.isLoading = true;
        if (this.paymentType != null) {
            this.fetchProducts();
        }
    }

    fetchProducts() {
        getProductList({ paymentType: this.paymentType, mainContractorId: this.mainContractorId })
            .then(result => {
                console.log('result:', result);
                this.productOptions = Object.keys(result).map(key => ({
                    label: result[key],
                    value: key
                }));
                console.log('Products fetched:', this.productOptions);
                console.log('this.paymentRecord:', this.paymentRecord);
                if (this.paymentRecord) {
                    this.form = {
                        type: this.paymentRecord.Type__c,
                        product: this.paymentRecord.Product__c,
                        amount: this.paymentRecord.Amount__c,
                        note: this.paymentRecord.Notes__c
                    };
                    // if (this.form.type) {
                    //     this.updateProductOptions(this.form.type);
                    // }else {
                    //     this.resetForm(); 
                    // }
                }
                
            })
            .catch(error => {
                console.error('Error fetching products:', error);
            });
            this.isLoading = false;
    }
   

    get modalTitle() {
        return 'Add ' + this.paymentType;
    }

    get saveButtonLabel() {
        if (this.paymentRecord) {
            return this.paymentType === 'Additional Payment'
                ? 'Save Payment'
                : 'Save Deduction';
        } else {
            return this.paymentType === 'Additional Payment'
                ? 'Add Payment'
                : 'Add Deduction';
        }
    }

     get isPayment() {
        return this.paymentType === 'Additional Payment';
    }
    updateProductOptions(selectedType) {
        if (this.dependentMap[selectedType]) {
            this.productOptions = this.dependentMap[selectedType].map(prod => ({
                label: prod,
                value: prod
            }));
        } else {
            this.productOptions = [];
        }
        if (!this.form.product || !this.productOptions.some(p => p.value === this.form.product)) {
            this.form.product = null;
        }
    }


    handleChange(event) {
        const field = event.target.dataset.field;
        let value = event.target.value;
        this.form = { ...this.form, [field]: value};
    }



    convertToSalesforceDate(ddmmyyyy) {
        if (!ddmmyyyy) return null;

        const [dd, mm, yyyy] = ddmmyyyy.split('/');
        return `${yyyy}-${mm.padStart(2, '0')}-${dd.padStart(2, '0')}`;
    }


    async saveAdjustment() {
        let errors = [];

        //  Basic field validations
        if (!this.form.amount || this.form.amount <= 0) {
            errors.push('Amount (must be greater than 0)');
        }

        if (!this.form.product) {
            errors.push('Product');
        }

        if (errors.length > 0) {
            this.showToast('Required field missing or invalid', 'Please add ' + errors.join(', '), 'error');
            return;
        }

        this.isLoading = true;

        try {
            const typeValue = this.paymentType;
            const payload = {
                recordId: this.paymentRecord ? this.paymentRecord.Id : null,
                driverId: this.driverId,
                contractorId: this.mainContractorId,
                weekStart: this.convertToSalesforceDate(this.weekStartDate),
                weekEnd: this.convertToSalesforceDate(this.weekEndDate),
                typeValue: typeValue,
                productValue: this.form.product,
                amount: parseFloat(this.form.amount),
                endUserId: this.endUserId,
                depotId: this.depotId,
                notes: this.form.note
            };

            //  Only run validation for Deduction types
            const currentLabel = this.saveButtonLabel;
            const isDeductionAction =
                currentLabel === 'Add Deduction' || currentLabel === 'Save Deduction';

            if (isDeductionAction) {
                const validationResult = await validateAdjustment({
                    amount: payload.amount,
                    typeValue: typeValue,
                    driverId: this.driverId,
                    weekStart: this.convertToSalesforceDate(this.weekStartDate),
                    weekEnd: this.convertToSalesforceDate(this.weekEndDate),
                    endUserId: this.endUserId,
                    depotId: this.depotId,
                    contractorId: this.mainContractorId,
                    adjustmentRecordId: this.paymentRecord?.Id || null
                });

                console.log('adjustmentRecordId ---->',this.paymentRecord?.Id);
                if (!validationResult.isValid) {
                    this.showToast('Validation Failed', validationResult.message, 'error');
                    this.isLoading = false;
                    return; // stop save
                }
            }

            // Proceed with save if validation passes or not deduction
            const result = await savePaymentAdjustment({
                adjustmentJson: JSON.stringify(payload)
            });

            if (result.error) {
                this.showToast('Error', result.error, 'error');
            } else {
                const successMessage = this.paymentRecord
                    ? 'edited successfully.'
                    : 'Adjustment saved successfully!';

                this.showToast('Success', successMessage, 'success');
                this.dispatchEvent(new CustomEvent('refreshpayments', {detail: { driverId: this.driverId }, bubbles: true, composed: true }));
                this.closeModal();
            }
        } catch (error) {
            console.error('Error saving adjustment', error);
            this.showToast('Error', error.body?.message || error.message || 'Unexpected error', 'error');
        } finally {
            this.isLoading = false;
        }
    }



    closeModal() {
        this.resetForm();
        this.dispatchEvent(new CustomEvent('close', { bubbles: true, composed: true }));
    }
    cancelModal() {
        this.dispatchEvent(new CustomEvent('cancel'));
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }
}