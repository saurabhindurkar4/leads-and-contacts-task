import { LightningElement, track } from 'lwc';
import fetchLeads from '@salesforce/apex/LeadController.fetchLeads';
import getLeadSources from '@salesforce/apex/LeadController.getLeadSources';
import syncContactsToOrgB from '@salesforce/apex/SyncContactsController.syncContactsToOrgB';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class LeadsSearchAndFilter extends LightningElement {
    @track leads = {};
    @track leadSourceOptions = [];
    @track searchKey = '';
    @track selectedLeadSource = '';
    @track pageSize = 5;
    @track pageNumber = 1;
    @track totalRecords = 0;
    @track totalPages = 0;
    showSpinner = false;
    isDisabled = false;

    columns = [
        { label: 'Name', fieldName: 'Name', type: 'text' },
        { label: 'Company', fieldName: 'Company', type: 'text' },
        { label: 'Lead Source', fieldName: 'LeadSource', type: 'text' },
        { label: 'Status', fieldName: 'Status', type: 'text' },
        { label: 'Email', fieldName: 'Email', type: 'email' }
    ];

    connectedCallback() {
        this.loadLeadSources();
        this.loadLeads();
    }

    //loading all the lead sources from picklist
    loadLeadSources() {
        getLeadSources()
            .then((data) => {
                this.leadSourceOptions = [{ label: 'All', value: '' }];
                data.forEach(src => {
                    this.leadSourceOptions.push({ label: src, value: src });
                });
            })
            .catch(error => {
                console.error('Error loading lead sources:', error);
            });
    }

    //loading the leads
    loadLeads() {
        fetchLeads({
            searchKey: this.searchKey,
            leadSource: this.selectedLeadSource,
            pageSize: this.pageSize,
            pageNumber: this.pageNumber
        })
            .then(result => {
                this.leads.data = result.leads;
                this.totalRecords = result.totalRecords;
                this.totalPages = Math.ceil(this.totalRecords / this.pageSize);
            })
            .catch(error => {
                this.leads.error = error;
                console.error('Error fetching leads:', error);
            });
    }

    //call loadleads again as User starts search
    handleSearchChange(event) {
        this.searchKey = event.target.value;
        this.pageNumber = 1;
        this.loadLeads();
    }

    //call loadleads again if user changes the source
    handleLeadSourceChange(event) {
        this.selectedLeadSource = event.detail.value;
        this.pageNumber = 1;
        this.loadLeads();
    }

    //call loadleads if page size is updated
    handlePageSizeChange(event) {
        const value = parseInt(event.target.value, 10); //converting string to number
        this.pageSize = value > 0 ? value : 5;
        this.pageNumber = 1;
        this.loadLeads();
    }

    handlePrev() {
        if (this.pageNumber > 1) {
            this.pageNumber--;
            this.loadLeads();
        }
    }

    handleNext() {
        if (this.pageNumber < this.totalPages) {
            this.pageNumber++;
            this.loadLeads();
        }
    }

    //checking if the first page
    get isFirstPage() {
        return this.pageNumber === 1;
    }

    //checking if the last page
    get isLastPage() {
        return this.pageNumber === this.totalPages;
    }

//syncing contacts
handleSyncContacts() {
    this.showSpinner = true;
    syncContactsToOrgB()
        .then((result) => { 
            console.log(result);
            this.showSpinner = false;
            if(result === true){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Contacts Syncing has been initiated, you will be notified once it is completed!',
                    variant: 'success'
                })
            );
           }else{
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'No Contacts to Sync',
                    message: 'There are no contacts available to sync!!!',
                    variant: 'warning'
                })
            );
           }
        })
        .catch(error => {
            this.showSpinner = false;
            console.error('Sync error:', error);
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error syncing contacts',
                    message: error.body ? error.body.message : error.message,
                    variant: 'error'
                })
            );
        });
}
}
