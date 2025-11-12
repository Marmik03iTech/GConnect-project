import { LightningElement,track,api,wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import getApplicationDetails from '@salesforce/apex/AccountDuplicateChecker.getApplicationDetails';
import updateAssociation from '@salesforce/apex/ScFlowFinishProcess.updateAssociation';
import createAccount from '@salesforce/apex/ScFlowFinishProcess.createAccount';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class AssociateApplicationWithAccount extends LightningElement {

    @api recordId;
    @track matchedAccounts = [];
    @track selectedAccountId = '';
    @track noMatches = false;
    @track isLoading = false;
    @track showSuccessMessage = false;
    @track showErrorMessage = false;
    @track showMessage = false;
    @track showCreateAccMessage = false;
    @track showDuplicateData = false;
    @track assMessage = '';


    @wire(CurrentPageReference)
    getPageReference(pageRef) {
        if (pageRef && pageRef.state && this.recordId == undefined) {
            this.recordId = pageRef.state.recordId || pageRef.state.c__recordId;
            console.log('this.recordId',this.recordId);
            if (this.recordId) {
                this.fetchMatchedAccounts();
            }
        }
    }

    connectedCallback(){
        if (this.recordId) {
            this.fetchMatchedAccounts();
        }
    }

    async fetchMatchedAccounts() {
        this.isLoading = true;
        this.noMatches = false;
        this.selectedAccountId = '';
        console.log('this.recordId', this.recordId);
    this.showDuplicateData = true;
        try {
            const result = await getApplicationDetails({ appID: this.recordId });
            console.log('result', result);
            this.isLoading = false;
    
            const matchedMap = result?.matchedAccounts || {};
            const matchedList = [];

            for (let accId in matchedMap) {
                const acc = matchedMap[accId];
                const fieldValues = acc.fieldValues || {};
                const matchedFields = acc.MatchedField || [];

                matchedList.push({
                    id: acc.accountId,
                    name: acc.accountName,
                    email: fieldValues['Email__c'] || '',
                    niNumber: fieldValues['National_Insurance_Number__c'] || '',
                    dlNumber: fieldValues['Driving_Licence_Number__c'] || '',
                    matchedFields: matchedFields,
                    isSelected: false
                });
            }
    
            this.matchedAccounts = matchedList;
            this.noMatches = matchedList.length === 0;
        } catch (error) {
            console.error('Error fetching matched accounts:', error);
            this.noMatches = true;
        }
    }

    get isNoneSelected() {
        return this.selectedAccountId === 'none';
    }

    handleAccountSelection(event) {
        this.selectedAccountId = event.target.value;

        this.matchedAccounts = this.matchedAccounts.map(acc => ({
            ...acc,
            isSelected: acc.id === this.selectedAccountId
        }));
    }

    async handleAssociate() {
        this.isLoading = true;
        if (!this.selectedAccountId) {
            this.showErrorMessage = true;
            this.assMessage = 'Please select an account to associate.';
            return;
        }

        if (this.selectedAccountId === 'none') {
            try {
                console.log('this.selectedAccountId',this.selectedAccountId);
                await createAccount({ applicationId: this.recordId});
                this.showDuplicateData = false;
                this.showMessage = true;
                this.showSuccessMessage = true;
                // this.showErrorMessage = false;
                this.assMessage = 'New Account Associated Successfully!!';
                this.isLoading = false;
            } catch (error) {
                this.assMessage = error.body ? error.body.message : 'Failed to associate account';
                this.showDuplicateData = true;
                this.showMessage = true;
                this.showSuccessMessage = false;
                // this.showErrorMessage = true;

                this.showToast('Error', this.assMessage, 'error');
                this.isLoading = false;
                console.log('this.assMessage',this.assMessage);
                
            }
        }else {
            try {
                console.log('this.selectedAccountId',this.selectedAccountId);
								await createAccount({ applicationId: this.recordId, accountId: this.selectedAccountId });
                //await updateAssociation({ applicationId: this.recordId, accountId: this.selectedAccountId });

                this.showDuplicateData = false;
                this.showMessage = true;
                this.showSuccessMessage = true;
                // this.showErrorMessage = false;
                
                this.assMessage = 'Account associated successfully!!';
                this.isLoading = false;
            } catch (error) {
                // this.showErrorMessage = true;
                this.showSuccessMessage = false;
                this.showDuplicateData = true;
                this.showMessage = true;
                this.assMessage = error.body ? error.body.message : 'Failed to associate account';
                this.showToast('Error', this.assMessage, 'error');
                this.isLoading = false;
            }
        }
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }

}