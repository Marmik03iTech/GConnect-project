import { LightningElement , track} from 'lwc';
import connectRedandBlacklogo from '@salesforce/resourceUrl/connectRedandBlacklogo';
import comingSoon from '@salesforce/resourceUrl/comingSoon';

const actions = [
    { label: 'Show details', name: 'show_details' },
    { label: 'Delete', name: 'delete' },
];

const columns = [
    { label: 'Name', fieldName: 'name',sortable: "true",hideDefaultActions : "false"},
    { label: 'Website', fieldName: 'website', type: 'url',sortable: "true",hideDefaultActions : "false"},
    { label: 'Phone', fieldName: 'phone', type: 'phone',sortable: "true",hideDefaultActions : "false"},
    { label: 'Balance', fieldName: 'amount', type: 'currency',sortable: "true",hideDefaultActions : "false"},
    { label: 'Close At', fieldName: 'closeAt', type: 'date',sortable: "true",hideDefaultActions : "false"},
    {
        type: 'action',
        typeAttributes: { rowActions: actions },
    },
];
const columns1 = [
    { label: 'Name', fieldName: 'name',sortable: "true",hideDefaultActions : "false"},
    { label: 'Website', fieldName: 'website', type: 'url',sortable: "true",hideDefaultActions : "false"},
    { label: 'Phone', fieldName: 'phone', type: 'phone',sortable: "true",hideDefaultActions : "false"},
    { label: 'Balance', fieldName: 'amount', type: 'currency',sortable: "true",hideDefaultActions : "false"},
    { label: 'Close At', fieldName: 'closeAt', type: 'date',sortable: "true",hideDefaultActions : "false"},
    {
        type: 'action',
        typeAttributes: { rowActions: actions },
    },
];

export default class ConnectContractorsPage extends LightningElement {
    connectRedandBlacklogo = connectRedandBlacklogo;
    
    comingSoon = comingSoon;

    @track activeTab = 'tab-default-1';
    @track tab1Selected = true;
    @track tab2Selected = false;
    @track tab3Selected = false;
    @track tab4Selected = false;
    @track tab5Selected = false;
    tab1Class = 'slds-is-active';

    @track sortBy;
    @track sortDirection;

    columns = columns;
    columns1 = columns1;
     data = [{
                name: 'name',
                website: 'www.salesforce.com',
                amount: 44,
                phone: 'jhg',
                closeAt: new Date(
                    Date.now() + 86400000 * Math.ceil(Math.random() * 20)
                )
            },
            {
                name: 'name',
                website: 'www.salesforce.com',
                amount: 44,
                phone: 'jhg',
                closeAt: new Date(
                    Date.now() + 86400000 * Math.ceil(Math.random() * 20)
                )
            },
            {
                name: 'abcd',
                website: 'pwww.salesforce.com',
                amount: 41,
                phone: 'jhg',
                closeAt: new Date(
                    Date.now() + 86400000 * Math.ceil(Math.random() * 20)
                )
            }];



    connectedCallback() {
        
        const style = document.createElement('style');
        style.innerText = `
                    
                    lightning-combobox label {
                        color: #0C101F !important;
                        font-size: 15px !important;
                        color: #0C101F !important;
                    }
                    lightning-combobox button {
                        border: 1.5px solid #0C101F !important;
                    }
                    lightning-combobox lightning-icon {
                        background-color: #000 !important;
                        width: 17px !important;
                        height: 17px !important;
                        display: flex !important;
                        justify-content: center !important;
                        align-items: center !important;
                    }
                    lightning-combobox svg {
                        fill: #fff !important;
                        width: 13px !important;
                        height: 13px !important;
                    }

                    .filter_search_part input:focus {
                        box-shadow: 0 0px 3px #D5493D, 0 0px 0px #D5493D !important;
                    }
                    lightning-datatable lightning-primitive-resize-handler {
                        display: none !important;   
                        
                    }
                    .slds-th__action,lightning-datatable .slds-grid_align-spread,lightning-datatable .slds-grid_align-end {
                        justify-content: center !important;
                        color: #0C101F; !important;
                    }
                    lightning-datatable table, lightning-datatable td , lightning-datatable th {
                        border:0 !important;
                    }
                    
                    

                `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 100);


    }

    handleTabClick(event) {
        const tabId = event.target.id.split('__item')[0];
        this.activeTab = tabId;
        this.updateTabSelection(tabId);
    }

    updateTabSelection(tabId) {
        console.log('tabId',tabId);
        if (tabId ===  'tab-default-1') {
            this.tab1Selected = true;
            this.tab1Class = 'slds-is-active';
            this.tab2Class = '';
            this.tab3Class = '';
            this.tab4Class = '';
            this.tab5Class = '';
            this.tab2Selected = false;
            this.tab3Selected = false;
            this.tab4Selected = false;
            this.tab5Selected = false;
        }
        else if(tabId === 'tab-default-2'){
            this.tab1Class = '';
            this.tab2Class = 'slds-is-active';
            this.tab3Class = '';
            this.tab4Class = '';
            this.tab5Class = '';
            this.tab1Selected = false;
            this.tab2Selected = true;
            this.tab3Selected = false;
            this.tab4Selected = false;
            this.tab3Selected = false;
        }
        else if(tabId === 'tab-default-3'){
            this.tab1Class = '';
            this.tab2Class = '';
            this.tab3Class = 'slds-is-active';
            this.tab4Class = '';
            this.tab5Class = '';
            this.tab1Selected = false;
            this.tab2Selected = false;
            this.tab3Selected = true;
            this.tab4Selected = false;
            this.tab5Selected = false;
        }        
        else if(tabId === 'tab-default-4'){
            this.tab1Class = '';
            this.tab2Class = '';
            this.tab3Class = '';
            this.tab4Class = 'slds-is-active';
            this.tab5Class = '';
            this.tab1Selected = false;
            this.tab2Selected = false;
            this.tab3Selected = false;
            this.tab4Selected = true;
            this.tab5Selected = false;
        }        
        else if(tabId === 'tab-default-5'){
            this.tab1Class = '';
            this.tab2Class = '';
            this.tab3Class = '';
            this.tab4Class = '';
            this.tab5Class = 'slds-is-active';
            this.tab1Selected = false;
            this.tab2Selected = false;
            this.tab3Selected = false;
            this.tab4Selected = false;
            this.tab5Selected = true;
        }        
       
    }

    handleRowAction(event) {
        console.log('event',event.detail);
        const actionName = event.detail.action.name;
      
        const row = event.detail.row;
        switch (actionName) {
            case 'delete':
                this.deleteRow(row);
                break;
            case 'show_details':
                this.showRowDetails(row);
                break;
            default:
        }
    }
    
    handleRowSelection(event) {
        console.log('event.detail.config.action',event.detail.config.action);
        const selectedRows = event.detail.selectedRows;
        console.log('Selected row ID:', selectedRows);
        
        
    }

    doSorting(event) {
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.sortData(this.sortBy, this.sortDirection);
    }

    sortData(fieldname, direction) {
        let parseData = JSON.parse(JSON.stringify(this.data));
        // Return the value stored in the field
        let keyValue = (a) => {
            return a[fieldname];
        };
        // cheking reverse direction
        let isReverse = direction === 'asc' ? 1: -1;
        // sorting data
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; // handling null values
            y = keyValue(y) ? keyValue(y) : '';
            // sorting values based on direction
            return isReverse * ((x > y) - (y > x));
        });
        this.data = parseData;
    }    
    


}